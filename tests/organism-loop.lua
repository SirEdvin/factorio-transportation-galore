-- Unmodified vanilla recipes: a full trip must spend 2.5 and earn nothing.
local s=require('organism-scene')
script.on_event(defines.events.on_tick,function(event)
  local b,t=storage,event.tick-2
  if t==0 then
    game.forces.player.technologies['tg-organism-growth-1'].researched=true
    game.forces.player.technologies['fluid-handling'].researched=true
    b.core=s.put(s.core,0,0)
    b.fill=s.put(s.asm,-4,0,'water-barrel')
    b.empty=s.put(s.asm,4,0,'empty-water-barrel')
    b.i=s.port(b.fill,'water');b.j=s.port(b.empty,'water')
  elseif t==300 then
    assert(s.read(b.core).members[b.empty.unit_number] and s.read(b.core).members[b.fill.unit_number])
    s.balance(b.core,0,0)
    s.stock(b.empty,'water-barrel',1)
  elseif t>300 and t%60==0 then
    local c=s.read(b.core)
    log('TG_LOOP '..serpent.line{t,b.fill.products_finished,b.empty.products_finished,c.transfer,c.growth})
    s.near(c.growth,0)
    if t==360 or t==1500 then
      assert(c.served==0 and b.empty.products_finished==b.fill.products_finished+1)
      assert(b.empty.get_output_inventory().get_item_count('barrel')==1)
      s.near(b.empty.get_fluid(b.j).amount,50)
      assert(s.input(b.fill).is_empty() and not b.fill.get_fluid(b.i))
      s.near(c.transfer,0)
      if t==360 then s.balance(b.core,22.5,0)
      else log('TG_DELIVERED nine paid trips; no income or overdraft');script.finish_test(true) end
    elseif t%120==0 then
      assert(b.fill.products_finished==b.empty.products_finished and c.served==1)
      s.near(c.transfer,22.5-2.5*b.fill.products_finished)
      if t==1440 then assert(b.fill.products_finished==9) end
      assert(s.input(b.empty).get_item_count('water-barrel')==1 and s.input(b.fill).is_empty())
      assert(b.empty.get_output_inventory().is_empty() and b.fill.get_output_inventory().is_empty())
      assert(not b.fill.get_fluid(b.i) and not b.empty.get_fluid(b.j))
    else
      assert(c.served==1 and b.empty.products_finished==b.fill.products_finished+1)
      s.near(c.transfer,22.5-2.5*b.fill.products_finished-1.5)
    end
  end
  if t>=300 then b.fill.energy=100000;b.empty.energy=100000 end
end)
