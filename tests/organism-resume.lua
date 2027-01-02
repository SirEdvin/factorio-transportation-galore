-- At one boundary: a paid tip, a partial iron delivery, two rotating sources,
-- a direct handoff ready to fund another turn, and a sleeping twin.
local s=require('organism-scene')
local iron,gear='iron-plate','iron-gear-wheel'
local ids=defines.wire_connector_id
local function plant(x)
  local b={x=x,c=s.put(s.core,x,0),a=s.put(s.chest,x-3,0),z=s.put(s.chest,x,4),
    mill=s.put(s.asm,x+4,0,gear),lab=s.put(s.asm,x,-4,'automation-science-pack')}
  b.reader=s.put('small-electric-pole',x-4,-3)
  assert(b.c.get_wire_connector(ids.combinator_output_green,true).connect_to(b.reader.get_wire_connector(ids.circuit_green,true)))
  s.set(b.c,'report',true)
  return b
end
local function served(b)
  return b.reader.get_signal({type='virtual',name='signal-R'},ids.circuit_green)
end
local function sample(b)
  local c=s.read(b.c);local a,z=b.a.get_item_count(),b.z.get_item_count()
  local n=s.input(b.mill).get_item_count(iron)
  local out=b.mill.get_output_inventory().get_item_count(gear);local taken=s.input(b.lab).get_item_count(gear)
  assert(a+z+n==24 and out+taken==1)
  assert(c.members[b.a.unit_number] and c.members[b.z.unit_number] and c.members[b.mill.unit_number] and c.members[b.lab.unit_number])
  assert(c.target==b.tip.unit_number and not c.members[b.tip.unit_number])
  local who=c.consumer==b.mill.unit_number and 'mill' or c.consumer==b.lab.unit_number and 'lab'
  local from=c.sources['stock:iron-plate:normal']
  local source=from==b.a.unit_number and 'a' or from==b.z.unit_number and 'z'
  assert(who and source and c.turns[b.mill.unit_number])
  return table.concat({a,z,n,out,taken,c.elapsed,c.budget,c.steps,c.paid,c.growth,c.transfer,c.served,served(b),
    who,source,c.turns[b.mill.unit_number],c.turns[b.lab.unit_number] or 0},':')
end
local function advance(t,b)
  if t==540 then
    b.tip=s.put(s.chest,b.x+19,0);s.balance(b.c,1.5,35.25)
    s.stock(b.a,iron,12);s.stock(b.z,iron,12)
  elseif t==600 then
    local c=s.read(b.c);assert(c.served==1 and c.transfer==.5 and s.input(b.mill).get_item_count()==1,serpent.line(c))
    assert(b.mill.get_output_inventory()[1].set_stack{name=gear,count=1})
  elseif t==659 then
    local c=s.read(b.c);assert(c.steps>0 and c.transfer==.5 and c.paid==math.ceil(c.steps/60))
    if b.x<0 then assert(c.elapsed==59 and c.budget==1770 and served(b)==1)
    else assert(c.elapsed==23 and c.budget==690 and served(b)==0) end
  elseif t==(b.x<0 and 660 or 717) then
    local c=s.read(b.c);assert(c.elapsed==0 and c.served==2 and s.input(b.lab).get_item_count(gear)==1,serpent.line(c))
    assert(s.input(b.mill).get_item_count()==4 and b.a.get_item_count()==10 and b.z.get_item_count()==10)
    s.near(c.transfer,.9)
  end
end
local function step(t,b,joined)
  if t==0 then
    game.forces.player.technologies['tg-organism-growth-1'].researched=true
    b.left=plant(-40);b.right=plant(40)
  end
  if t<540 then return end
  advance(t,b.left);advance(t,b.right)
  if t==623 then s.hold(b.right.c,true)
  elseif t==670 then s.hold(b.right.c,false)
  elseif t==680 then
    -- The reporting wire alone keeps the silent condition in force.
    assert(s.read(b.right.c).elapsed==23)
    local output=b.right.c.get_wire_connector(ids.combinator_output_green,false)
    assert(output.disconnect_from(b.right.reader.get_wire_connector(ids.circuit_green,false)))
  end
  if t>=650 and t<=760 then
    local row=table.concat({t,sample(b.left),sample(b.right)},' ')
    log('TG_TRACE '..row)
    if joined and t>=660 then
      for i=0,2 do helpers.write_file('resume.txt',row..'\n',t>660,i) end
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick-2
  if t<0 or storage.done then return end
  step(t,storage,false)
  if not script.test_arg and (t==659 or t==661) then game.server_save(t==659 and 'before' or 'after') end
  if t==760 then
    storage.done=true;log('TG_DELIVERED partial, payment, blocked, sleeping twin')
    if script.test_arg then script.finish_test(true) else game.server_save('tg');log('TG_SAVED') end
  end
end)
return step
