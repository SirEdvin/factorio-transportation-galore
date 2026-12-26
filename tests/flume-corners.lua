-- Equal 26-step laps, nine steps from pickup to delivery. A separate gate holds the queue.
local place=require('flume-scene')
local check=require('profile')
local ore,crate='iron-ore','tg-flume-crate'
local steel='tg-flume-steel-crate'
local cold
script.on_init(function()
  check()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({12,20},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-9,34 do for y=-4,50 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-9,-4},{35,51}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
script.on_load(function() cold=storage.saved end)
local function loop(s,x,y,bent,advanced,fluid,period,queued)
  local a={path={},period=period}
  local function at(name,i,j,d)
    return assert(s.create_entity{name=name,position={x+i+.5,y+j+.5},direction=d or 0,force='player',raise_built=true})
  end
  at('electric-energy-interface',-6,4);at('substation',-2,4)
  local points=bent and {{5,0},{5,1},{4,1},{4,2},{5,2},{5,7},{0,7}} or {{11,0},{11,2},{0,2}}
  local i,j=1,0
  local function run(u,v)
    while i~=u or j~=v do
      local d=u>i and 4 or u<i and 12 or v>j and 8 or 0
      local step=#a.path
      if i==0 and j==1 then
        a.pump,a.reserve=place(s,'player',x+i,y+j,d,advanced and 'advanced-pump' or 'pump',
          {mode=fluid,target=queued and 6 or 1})
      elseif queued and step==9 then
        local gate=at('tg-flume-sluice',i,j,d)
        local ctrl=at('constant-combinator',i+2,j)
        local red=defines.wire_connector_id.circuit_red
        assert(ctrl.get_wire_connector(red,true).connect_to(gate.get_wire_connector(red,true)))
        a.signal=ctrl.get_or_create_control_behavior().get_section(1)
        a.signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=-1})
      elseif step==0 or step==(queued and 10 or 9) then
        local service=step==0 and 'pickup' or 'delivery'
        place(s,'player',x+i,y+j,d,'channel',{service=service,side=3})
        a[service]=at('wooden-chest',i+(d==8 and 1 or 0),j-(d==4 and 1 or 0))
      else at('tg-flume-channel',i,j,d) end
      a.path[step+1]={x+i+.5,y+j+.5}
      i=i+(u>i and 1 or u<i and -1 or 0);j=j+(v>j and 1 or v<j and -1 or 0)
    end
  end
  for _,p in ipairs(points) do run(p[1],p[2]) end
  run(0,0);run(1,0)
  assert(#a.path==26)
  at('pipe',-1,1);at('pipe',-2,1)
  assert(a.pump.add_fluid_segment_fluid(1,{name=fluid,amount=150})==150)
  a.area={{x,y},{x+12,y+8}}
  return a
end
-- Independent geometric oracle: quadratic between adjacent edge midpoints, centered on a seat.
local function witness(a,b,step)
  local i=math.floor(step+.5)
  local u=step-i+.5
  local before,seat,after=a.path[(i-1)%26+1],a.path[i%26+1],a.path[(i+1)%26+1]
  local function axis(k) return seat[k]+((1-u)^2*(before[k]-seat[k])+u^2*(after[k]-seat[k]))/2 end
  local p=b.position
  assert(math.abs(p.x-axis(1))<1/256 and math.abs(p.y-axis(2))<1/256,
    serpent.line{game.tick,step,p,axis(1),axis(2)})
end
local function track(s,a,t,row)
  if not a.box then
    a.box=s.find_entities_filtered{name='tg-flume-float',area=a.area}[1]
    if not a.box then assert(t<190);return end
    a.launch=t+2*a.period
  end
  local b=a.box
  local elapsed=t-a.launch
  if elapsed<0 then assert(b.get_item_count(ore)==0);return end
  if elapsed>26*a.period then return end
  local count=elapsed<9*a.period and 48 or 0
  assert(b.get_item_count(crate)==1 and b.get_item_count(ore)==count and a.delivery.get_item_count(ore)==48-count)
  witness(a,b,2*math.floor(elapsed/2)/a.period)
  if elapsed==9*a.period then a.arrived=t end
  row[#row+1]=string.format('%d:%g:%g:%d',b.unit_number,b.position.x,b.position.y,count)
end
local function queue(s,a,t,row)
  local boats=s.find_entities_filtered{name='tg-flume-float',area=a.area}
  local total=a.pickup.get_item_count(ore)+a.delivery.get_item_count(ore)
  assert(#boats+a.reserve.get_item_count()==(a.stocked or 0))
  for _,b in pairs(boats) do
    if not a.ids[b.unit_number] then
      a.order[#a.order+1]=b
      a.ids[b.unit_number]=#a.order
    end
    assert(b.get_item_count(a.ids[b.unit_number]%2==1 and crate or steel)==1)
  end
  for i,b in ipairs(a.order) do
    assert(b.valid and a.ids[b.unit_number]==i)
    local n=b.get_item_count(ore)
    total=total+n
    local loaded=(a.fed-a.pickup.get_item_count(ore))/48
    local delivered=a.delivery.get_item_count(ore)/48
    assert(n==(i>delivered and i<=loaded and 48 or 0))
    if t>=810 and t<=900 then witness(a,b,10-i);assert(n==48) end
    -- Crates not yet launched at save time can receive different unit numbers on a new server.
    row[#row+1]=string.format('%d:%g:%g:%d',i,b.position.x,b.position.y,n)
  end
  assert(total==a.fed)
  if a.stocked<6 and #boats==a.stocked then
    assert(a.reserve.insert{name=a.stocked%2==0 and crate or steel,count=1}==1)
    a.stocked=a.stocked+1
  end
  if a.fed<288 and a.pickup.get_item_count(ore)==0 then
    assert(a.pickup.insert{name=ore,count=48}==48);a.fed=a.fed+48
  end
  if t==900 then
    assert(#boats==6 and a.delivery.remove_item{name='copper-plate',count=1600}==1600)
    a.signal.clear_slot(1)
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if t==2 then
    local f=game.forces.player
    for _,tech in ipairs{'tg-hydraulic-flumes','tg-flume-pump-engineering','tg-flume-lubricant'} do f.technologies[tech].researched=true end
    storage.loops={}
    for i,period in ipairs{24,16,16,12} do
      for _,bent in ipairs{false,true} do
        table.insert(storage.loops,loop(s,bent and 20 or 0,(i-1)*10,bent,i%2==0,i>2 and 'lubricant' or 'water',period))
      end
    end
    local a=loop(s,0,40,true,false,'water',24,true)
    storage.queue=a;a.order={};a.ids={}
    assert(a.delivery.insert{name='copper-plate',count=1600}==1600)
  end
  if t<150 then return end
  if t==150 then
    for _,a in ipairs(storage.loops) do
      assert(a.reserve.insert{name=crate,count=1}==1 and a.pickup.insert{name=ore,count=48}==48)
    end
    local a=storage.queue
    a.stocked,a.fed=0,0
  end
  local row={t}
  for _,a in ipairs(storage.loops) do track(s,a,t,row) end
  queue(s,storage.queue,t,row)
  log('TG_TRACE '..table.concat(row,' '))
  local launch=storage.loops[2].launch
  if not cold and game.is_multiplayer() and launch then
    local offset=t-launch
    local name=offset==90 and 'enter' or offset==102 and 'leave' or t==850 and 'queue'
    if name then storage.saved=name;game.server_save(name) end
  end
  if t==1200 then
    for i=1,8,2 do
      local a,b=storage.loops[i],storage.loops[i+1]
      assert(a.launch==b.launch and a.arrived==b.arrived and a.arrived==a.launch+9*a.period)
      log('TG_PAIR '..a.period..' '..a.launch..' '..a.arrived)
    end
    assert(storage.queue.delivery.get_item_count(ore)==288)
    storage.done=true;log('TG_DELIVERED paired laps and FIFO queue '..tostring(cold))
    if script.test_arg then script.finish_test(true) else game.server_save('tg');log('TG_SAVED') end
  end
end)
