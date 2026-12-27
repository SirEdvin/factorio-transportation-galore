local scene=require('biter-scene')
scene.prepare()
local ammo,iron,feed=scene.ammo,scene.iron,scene.feed
local function active(panel) return panel.repeat_route.state end
script.on_event(defines.events.on_tick,function(e)
  local t=e.tick
  local p=game.connected_players[1]
  if not p or t<3 then return end
  if not storage.n then
    p.teleport({-10,3});p.zoom=1
    p.force.technologies['tg-biter-capacity'].researched=true
    local n=scene.line(0,true,false)
    storage.n=n;scene.stock(n[2],feed,12)
    p.opened=n[1];return
  end
  local n=storage.n
  local panel=p.gui.relative.tg_colony
  if panel and not storage.panel then
    p.print('Enable Repeat these stops. Keep the nest open.')
    storage.panel=panel;log('TG_PANEL');return
  end
  local first=panel and panel.stops.children[1].children[2].elem_value
  if type(first)=='table' then first=first.name end
  if panel and (not storage.stage and active(panel) or
      storage.stage==1 and storage.pick and not storage.edit and first==iron or
      storage.stage==2 and storage.pick and not storage.disabled and not active(panel)) then
    log('TG_EDIT '..t..' '..tostring(active(panel)))
    if not storage.stage then
      assert(active(panel));storage.stage=1
      scene.stock(n[3],ammo,36);scene.stock(n[3],iron,40);scene.hatch(n[1],1)
    elseif storage.stage==1 then
      assert(active(panel) and storage.pick and first==iron)
      storage.edit=true
    else
      assert(not active(panel) and storage.pick and #panel.stops.children==6)
      assert(n[6].to_be_deconstructed());n[6].cancel_deconstruction('player')
      storage.disabled=true
    end
  end
  if not storage.stage then return end
  local u=game.surfaces[1].find_entities_filtered{name='tg-cargo-biter'}[1]
  if u and scene.bags(ammo)==18 and not storage.pick then
    assert(scene.bags(iron)==20)
    -- Make the saved route incomplete until the player turns off repeat.
    if storage.stage==2 then assert(n[6].order_deconstruction('player')) end
    p.print(storage.stage==1 and 'Loaded. Move the plate pickup up once.' or 'Loaded again. Disable Repeat these stops.')
    game.take_screenshot{surface=p.surface,position={-2,0},resolution={992,448},zoom=1,
      path='loaded-'..storage.stage..'.png',show_gui=false,force_render=true,hide_clouds=true}
    storage.pick=t;log('TG_LOADED'..storage.stage..' '..t..' '..serpent.line(u.custom_status.label))
  end
  local a,b,c=n[4].get_item_count(ammo),n[5].get_item_count(iron),n[6].get_item_count(ammo)
  if a==8 and not storage.a then assert(b+c==0);storage.a=t end
  if b==20 and not storage.b then assert(storage.a and c==0);storage.b=t end
  if c==10 and not storage.c then assert(storage.b);storage.c=t end
  if storage.c and u and u.position.x< -6 and u.disabled_by_script then storage.trough=true end
  if storage.c and not u then
    assert(storage.trough and a==8 and b==20 and c==10)
    log('TG_ROUND '..storage.stage..' '..storage.a..' '..storage.b..' '..storage.c..' '..t..' pellets='..(12-n[2].get_item_count(feed)))
    if storage.stage==1 then
      assert(storage.edit)
      for i=4,6 do n[i].get_inventory(defines.inventory.chest).clear() end
      storage.stage=2;storage.a,storage.b,storage.c,storage.pick,storage.trough=nil,nil,nil,nil,nil
    else
      assert(storage.disabled and n[3].get_item_count()==0 and n[2].get_item_count(feed)==8)
      p.print('Both rounds settled. Close Factorio.')
      log('TG_DELIVERED two ordered rounds');script.on_event(defines.events.on_tick,nil)
    end
  end
end)