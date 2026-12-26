-- Each pump gets the same 60-second window after its first paid interval.
local check=require('profile')
local place=require('flume-scene')
local crate,ore='tg-flume-crate','iron-ore'
local function amount(e)
  local v=e.get_fluid_segment_fluid(1)
  return v and v.amount or 0
end
local function sum(a) return amount(a.left)+amount(a.right) end
local function near(a,b) assert(math.abs(a-b)<.00001,serpent.line{game.tick,a,b}) end
script.on_init(function()
  check();remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.request_to_generate_chunks({20,20},3);s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,60 do for y=-10,60 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true);log('TG_SCENE_READY')
end)
local function loop(s,x,y,tier,case)
  local f=game.forces.player
  local function at(name,i,j) return assert(s.create_entity{name=name,position={x+i+.5,y+j+.5},force=f}) end
  local function tile(i,j,d,role,tag) return place(s,f,x+i,y+j,d,role,tag) end
  local a={case=case,period=({24,16,16,12})[tier],fluid=tier>2 and 'lubricant' or 'water'}
  for i=0,6 do
    local c=tile(i,0,i==6 and 8 or 4,i==3 and 'sluice' or 'channel',i==1 and {service='pickup',side=3} or nil)
    if i==3 then a.gate=c end
    tile(i,3,i==0 and 0 or 12)
  end
  tile(6,1,8);tile(6,2,8);tile(0,2,0)
  a.p,a.r=tile(0,1,0,tier%2==0 and 'advanced-pump' or 'pump',{target=1,mode=a.fluid})
  a.left,a.right=at('pipe',-1,1),at('pipe',1,1)
  assert(a.left.get_fluid_segment_id(1)~=a.right.get_fluid_segment_id(1))
  local function supply(e,fluid,n) assert(e.add_fluid_segment_fluid(1,{name=fluid,amount=n})==n) end
  if case==1 then supply(a.left,a.fluid,150)
  elseif case==2 then supply(a.left,tier>2 and 'water' or 'lubricant',15);supply(a.right,a.fluid,95);at('pipe',2,1);supply(a.right,a.fluid,55)
  elseif case==3 then supply(a.left,a.fluid,71)
  else supply(a.left,a.fluid,71);supply(a.right,a.fluid,79) end
  if case>1 then assert(a.r.insert{name=crate,count=1}==1) end
  if case>2 then a.src=at('steel-chest',1,-1);assert(a.src.insert{name=ore,count=23}==23) end
  if case==4 then
    local c=at('constant-combinator',3,-1);local red=defines.wire_connector_id.circuit_red
    c.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=-1})
    assert(c.get_wire_connector(red,true).connect_to(a.gate.get_wire_connector(red,true)))
  end
  at('electric-energy-interface',-5,5);at('substation',-2,5)
  return a
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    check();storage.loops={}
    for _,k in ipairs{'tg-hydraulic-flumes','tg-flume-pump-engineering','tg-flume-lubricant'} do game.forces.player.technologies[k].researched=true end
    for i=1,4 do for j=1,4 do table.insert(storage.loops,loop(s,14*(i-1),12*(j-1),i,j)) end end
  end
  for _,a in ipairs(storage.loops) do
    if t==250 and a.case==3 then
      -- One unit short of a full prime: no launches or back billing.
      assert(not a.start and sum(a)==0 and a.r.get_item_count(crate)==1)
      assert(a.right.add_fluid_segment_fluid(1,{name=a.fluid,amount=79})==79)
    end
    if not a.start and a.p.custom_status.label[1]=='tg-flume.flow' then
      a.start=t;near(sum(a),(a.case==2 and 165 or 150)-18*4-a.period/60)
    end
    if t==500 then
      assert(a.start);a.before=sum(a)
      local p=a.p.position
      local boats=s.find_entities_filtered{name='tg-flume-float',area={{p.x-1,p.y-2},{p.x+7,p.y+3}}}
      assert(#boats==(a.case==1 and 0 or 1));a.boat=boats[1]
      if a.src then assert(a.src.get_item_count()==0 and a.boat.get_item_count(ore)==23) end
    elseif t==4100 then
      near(a.before-sum(a),60)
      if a.case==2 then near(amount(a.left),15) end
      if a.src then assert(a.boat.get_item_count(ore)==23) end
      if a.case==4 then assert(a.boat.position.x==a.gate.position.x and a.boat.position.y==a.gate.position.y) end
      log('TG_MINUTE '..serpent.line{a.case,a.fluid,a.period,a.before-sum(a)})
    elseif t==4101 then
      a.remaining=sum(a)
      local p=a.gate.position
      if a.case==1 then assert(a.gate.destroy{raise_destroy=true})
      elseif a.case==2 then place(s,'player',p.x-.5,p.y+.5,8,'pump')
      elseif a.case==3 then a.motor=assert(s.find_entity('tg-flume-motor',a.p.position))
      else
        for i=1,2 do place(s,'player',p.x-.5,p.y-.5+i,8) end
      end
    elseif t==4149 then
      local state=({'open','conflict','power','flow'})[a.case]
      assert(a.p.custom_status.label[1]=='tg-flume.'..state,serpent.line{a.case,a.p.custom_status})
      near(a.remaining-sum(a),a.case==4 and 8+48/60 or 0)
      if a.case==4 then assert(a.boat.position.y>a.gate.position.y and a.boat.get_item_count(ore)==23) end
    end
    if a.motor then a.motor.energy=0 end
  end
  if t==4149 then log('TG_DELIVERED 16 matched minutes, outages and live extensions');script.finish_test(true) end
end)
