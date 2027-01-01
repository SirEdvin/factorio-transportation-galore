-- At base speed a real claim interrupts a half-grown cosmetic vein. Freeze
-- both across a cold save; neither the membership nor the bill comes from art.
local s=require('organism-scene')
local function view(b)
  return remote.call('tg-organism-test','growth',b.core.unit_number)
end
local function shape(e)
  return remote.call('tg-organism-test','branch',e.unit_number).sprite
end
local cold=false
script.on_load(function() cold=storage.saved or false end)
script.on_event(defines.events.on_tick,function(event)
  local b,t=storage,event.tick-2
  if b.saved and not cold then return end
  if t==0 then
    b.core=s.put(s.core,0,0);b.box=s.put(s.chest,0,4);b.mill=s.put(s.asm,-3,0,'iron-gear-wheel')
  elseif t==120 then
    local stage,_,_,name=view(b)
    assert(stage==96 and s.read(b.core).growth==98);b.shape=name
  elseif t==240 then
    assert(view(b)==0 and shape(b.box)=='tg-organism-'..b.shape..'0')
  elseif t==420 then
    assert(s.read(b.core).growth==93 and s.read(b.core).members[b.mill.unit_number])
  elseif t==540 then
    local stage,vein=view(b)
    assert(stage==0 and vein>0 and vein<192);b.vein=vein
    b.new=s.put(s.chest,5,0)
  elseif t==639 then
    local stage,vein,_,name=view(b)
    assert(stage==63 and vein==b.vein);b.name=name
    s.hold(b.core,true)
  elseif t==660 then
    assert(s.read(b.core).steps==99 and s.read(b.core).growth==91)
    if not script.test_arg then b.saved=true;game.server_save('tg');log('TG_SAVED') end
  elseif t==690 then
    local stage,vein,_,name=view(b)
    assert(stage==63 and vein==b.vein and name==b.name)
    s.hold(b.core,false)
  elseif t==890 then
    assert(not s.read(b.core).members[b.new.unit_number])
  elseif t==891 then
    assert(s.read(b.core).growth==88 and shape(b.new)=='tg-organism-'..b.name..'0')
    s.stock(b.box,'iron-plate',8)
  elseif t==1100 then
    local stage,vein,done=view(b)
    assert(stage==0 and vein==0 and done and s.read(b.core).growth==88)
    assert(s.input(b.mill).get_item_count()==6 and b.box.get_item_count()==2)
    b.mill.destroy()
  elseif t==1104 then
    local _,_,done=view(b);assert(not done and s.read(b.core).growth==88)
    b.core.destroy()
  elseif t==1108 then
    assert(not remote.call('tg-organism-test','owner',b.box.unit_number) and b.box.get_item_count()==2)
    log('TG_DELIVERED anchored growth, pause, interrupted vein, contact, removal');script.finish_test(true)
  end
end)
