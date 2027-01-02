-- Selection is per player; replacing or losing a claim also refreshes a
-- stationary cursor. Never leave coordinate-bound corners on another surface.
local cfg=require('factory-organism.settings')
local guides={}
local function clear(index)
  local all=storage.organism.guides
  local view=all[index]
  if not view then return end
  for _,o in pairs(view.objects) do if o.valid then o.destroy() end end
  all[index]=nil
end
local function inspect(p)
  clear(p.index)
  local e=p.selected
  if not cfg.enabled or not e or not e.valid or not e.unit_number then return end
  local s=storage.organism
  local c=s.cores[e.unit_number] or s.owners[e.unit_number]
  if not c or not c.entity.valid or c.entity.force~=p.force or e.force~=p.force then return end
  local list={}
  s.guides[p.index]={id=c.id,objects=list}
  for _,n in pairs(c.nodes) do if n.entity.valid and n.entity~=e then
    local box=n.entity.selection_box
    local a,b=box.left_top,box.right_bottom
    local w=math.min(.55,(b.x-a.x)*.35)
    for _,x in ipairs{-1,1} do for _,y in ipairs{-1,1} do
      local l=(x<0 and a.x or b.x)+x*.12;local h=(y<0 and a.y or b.y)+y*.12
      for _,d in ipairs{{w,.065},{.065,w}} do
        local u,j=l-x*d[1],h-y*d[2]
        list[#list+1]=rendering.draw_rectangle{surface=e.surface,players={p},filled=true,draw_on_ground=true,
          color=n.kind=='root' and {1,.42,.18,.96} or {1,.77,.44,.95},left_top={math.min(u,l),math.min(j,h)},right_bottom={math.max(u,l),math.max(j,h)}}
      end
    end end
  end end
end
function guides.changed(c,added)
  local all=storage.organism.guides
  for _,p in pairs(game.connected_players) do
    local view=all[p.index]
    if view and view.id==c.id or added and p.selected==added then inspect(p) end
  end
end
function guides.register(listen)
  local ev=defines.events
  listen(ev.on_selected_entity_changed,function(event) inspect(game.get_player(event.player_index)) end)
  for _,id in ipairs{ev.on_player_left_game,ev.on_player_removed,ev.on_player_died,
      ev.on_player_changed_force,ev.on_player_changed_surface,ev.on_player_controller_changed} do
    listen(id,function(event) clear(event.player_index) end)
  end
end
return guides
