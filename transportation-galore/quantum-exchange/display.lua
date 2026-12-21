local X=require('quantum-exchange.exchange')
local display={}
local diode=defines.entity_status_diode
local symbols={interference='!',fault='×',capacity='×',sync='↻',success='✓',reset='↓',balance='≠',funding='+'}
local function target(n,x,y) return {entity=n.entity,offset={x,y}} end
function display.clear(n)
  for _,v in pairs(n.art) do if v.valid then v.destroy() end end
  n.art={}
  n.speed,n.charge,n.icon,n.status=nil,nil,nil,nil
end
function display.update(n,status,due)
  local e,r=n.entity,n.art
  if status~=n.status then
    local ok=status=='sync' or status=='success'
    local bad=status=='interference' or status=='fault' or status=='capacity'
    e.custom_status={label={'tg-q.'..status},diode=bad and diode.red or ok and diode.green or diode.yellow}
    n.status=status
  end
  if status=='off' then return end
  if not r.rings then
    r.rings=rendering.draw_animation{animation='tg-quantum-rings',target=target(n,0,-.516),surface=e.surface,animation_speed=0}
    r.digits=rendering.draw_text{text=string.format('%04d',n.cfg.frequency),color={1,.66,.16},surface=e.surface,
      target=target(n,0,.87),alignment='center',vertical_alignment='middle',scale=.82,scale_with_zoom=true,forces={e.force}}
    r.symbol=rendering.draw_text{text='',target=target(n,0,-1.69),alignment='center',vertical_alignment='middle',
      color={1,.94,.65},surface=e.surface,scale=.88,scale_with_zoom=true,forces={e.force}}
    r.bar=rendering.draw_line{from=target(n,-.59,1.18),to=target(n,.59,1.18),width=4,color={.08,.1,.1},surface=e.surface}
    r.fill=rendering.draw_line{from=target(n,-.59,1.18),to=target(n,.59,1.18),width=3,color={.25,.95,1},surface=e.surface}
  end
  local glyph=symbols[status] or '…'
  if r.symbol.text~=glyph then r.symbol.text=glyph end
  local charge=math.floor(100*n.bank.energy/X.capacity)
  if charge~=n.charge then
    r.fill.visible=charge>0
    if charge>0 then r.fill.to=target(n,-.59+1.18*charge/100,1.18) end
    n.charge=charge
  end
  local name
  if n.mass and n.mass>0 then
    for i=1,#n.inv do
      local s=n.inv[i]
      if s.valid_for_read then name=s.name; if name~='tg-counterweight' then break end end
    end
  end
  if n.icon~=name then
    if r.item then r.item.destroy(); r.item=nil end
    if name then r.item=rendering.draw_sprite{sprite='item/'..name,target=target(n,0,-.52),surface=e.surface,
      x_scale=.85,y_scale=.85,forces={e.force}} end
    n.icon=name
  end
  local speed=due and .08+1.52*((game.tick+X.duration-due)/X.duration)^2 or math.max(0,(n.speed or 0)-.46)
  if speed~=n.speed then r.rings.animation_speed=speed; n.speed=speed end
  if status=='success' then
    rendering.draw_circle{target=target(n,0,-.52),radius=1.09,filled=true,color={.73,1,1,.62},surface=e.surface,time_to_live=7}
    rendering.draw_circle{target=target(n,0,-.52),radius=1.15,width=5,color={1,.9,.57},surface=e.surface,time_to_live=13}
  end
end
return display
