local ledger=require('factory-organism.ledger')
local territory=require('factory-organism.territory')
local tendrils=require('factory-organism.tendrils')
local wanted=require('item-demand')
local inv=defines.inventory
local dispatch={}

local function contact(c,n)
  local e=n.entity
  return storage.organism.owners[n.id]==c and e.valid and e.operable and not e.to_be_deconstructed()
    and e.force==c.entity.force and e.surface==c.entity.surface
end
local function direction(e,i,kind)
  local box=e.get_fluid_box_prototype(i)
  if not box then return false end
  if box.production_type then return box.production_type==kind end
  for _,part in ipairs(box) do if part.production_type~=kind then return false end end
  return #box>0
end
local function source_inventory(n)
  local e=n.entity
  if e.has_flag('no-automated-item-removal') then return end
  if n.kind=='chest' then return e.get_inventory(inv.chest) end
  if n.kind=='machine' and e.get_inventory_name(inv.crafter_output)=='crafter_output' then
    local out=e.get_output_inventory()
    if out and out==e.get_inventory(inv.crafter_output) then return out end
  end
end
local function last(port) return port.supports_bar() and port.get_bar()-1 or #port end
local function before(a,b) return a.id<b.id end
-- A negative stock check needs neither recipe/quality lookups nor demand
-- sorting. A positive one is only a hint: the normal index and handoff
-- still enforce direction, bars, permissions and exact inventory identity.
local function has_stock(c)
  for _,n in pairs(c.nodes) do
    local e=n.entity
    if n.kind~='root' and e.operable then
      if e.fluids_count>0 and e.get_fluid_count()>0 then return true end
      local src
      if n.kind=='chest' then src=e.get_inventory(inv.chest)
      elseif n.kind=='machine' then src=e.get_output_inventory() end
      if src and not src.is_empty() then return true end
    end
  end
  return false
end
local function index(c,pass)
  pass.consumers={};pass.sources={}
  local function offer(key,n)
    local list=pass.sources[key]
    if not list then list={};pass.sources[key]=list end
    if list[#list]~=n then list[#list+1]=n end
  end
  for _,n in pairs(c.nodes) do
    if n.kind~='root' and contact(c,n) then
      local e=n.entity
      local class=n.kind=='machine' and 'output:' or 'stock:'
      if n.kind=='machine' and e.get_recipe() then pass.consumers[#pass.consumers+1]=n end
      local src=source_inventory(n)
      if src and not src.is_empty() then
        local seen={}
        for i=1,last(src) do
          local stack=src[i]
          if stack.valid_for_read then
            local key=class..stack.name..':'..stack.quality.name
            if not seen[key] then offer(key,n);seen[key]=true end
          end
        end
      end
      for i=1,e.fluids_count do
        local f=e.get_fluid(i)
        if f and (n.kind=='tank' or direction(e,i,'output')) then offer(class..'fluid:'..f.name,n) end
      end
    end
  end
  table.sort(pass.consumers,before)
  for _,list in pairs(pass.sources) do table.sort(list,before) end
end
local function count(stack) return stack.valid_for_read and stack.count or 0 end
local function items(a,b,ing,grade,recipe,q,limit)
  if b.has_flag('no-automated-item-insertion') then return 0 end
  local input=b.get_inventory(inv.crafter_input)
  local src=source_inventory(a)
  if not src or not input or src==input then return 0 end
  local moved=0
  for i=1,last(src) do
    local stack=src[i]
    if stack.valid_for_read and stack.name==ing.name and stack.quality.name==grade then
      local ok,need=wanted(b,input,stack,recipe,q)
      if not ok then break end
      -- No money is a visual fault only after stock and real demand agree.
      if limit<1 then return 0,true end
      local amount=math.min(math.floor(limit)-moved,need,stack.count)
      -- Item slots need not follow recipe order (mixed item/fluid recipes).
      -- Native restrictions reject the wrong slot. A partial move returns false.
      for j=1,#input do
        local old=stack.count
        input[j].transfer_stack(stack,amount)
        local accepted=old-count(stack)
        if accepted>0 then moved=moved+accepted;break end
      end
      if moved>=math.floor(limit) then break end
    end
  end
  return moved
end
local function fluids(a,b,ing,limit)
  local e=a.entity
  local j
  for k=1,b.fluids_count do
    local filter=b.get_fluid_filter(k)
    if filter and filter.name==ing.name and direction(b,k,'input') then
      if j then return 0 end
      j=k
    end
  end
  if not j then return 0 end
  local old=b.get_fluid(j)
  if old and old.name~=ing.name then return 0 end
  local need=math.min(ing.amount,b.get_fluid_capacity(j))-(old and old.amount or 0)
  if need<=0 then return 0 end
  for i=1,e.fluids_count do
    local f=e.get_fluid(i)
    if f and f.name==ing.name and (a.kind=='tank' or direction(e,i,'output'))
      and (not ing.minimum_temperature or f.temperature>=ing.minimum_temperature)
      and (not ing.maximum_temperature or f.temperature<=ing.maximum_temperature)
      and not (e.has_fluid_segment(i) and b.has_fluid_segment(j) and e.get_fluid_segment_id(i)==b.get_fluid_segment_id(j)) then
      if limit<=0 then return 0,true end
      local packet=e.remove_fluid(i,math.min(f.amount,limit,need))
      if packet then
        local accepted=b.add_fluid(j,packet)
        if accepted<packet.amount then
          packet.amount=packet.amount-accepted
          assert(e.add_fluid(i,packet)==packet.amount,'Organism fluid return failed')
        end
        return accepted
      end
    end
  end
  return 0
end
local function start(list,id)
  if id then for i,n in ipairs(list) do if n.id>id then return i end end end
  return 1
end
local function supply(c,pass,dest,recipe,q,ing,idx)
  local liquid=ing.type=='fluid'
  local scale=liquid and 100 or 1
  local grade=not liquid and recipe.prototype.get_ingredient_quality(idx,q).name
  local key=liquid and 'fluid:'..ing.name or ing.name..':'..grade
  local left=ing.amount
  for _,class in ipairs{'output:','stock:'} do
    local direct=class=='output:'
    local token=class..key
    local sources=pass.sources[token]
    if sources then
      local first=start(sources,c.sources[token])
      for offset=0,#sources-1 do
        local n=sources[(first+offset-1)%#sources+1]
        if left<=0 or pass.remaining<=0 or not liquid and pass.remaining<1 then break end
        if n~=dest and contact(c,n) and contact(c,dest) then
          local b=dest.entity
          local live,quality=b.get_recipe()
          if live~=recipe or quality~=q then return false end
          -- An unaffordable output must not hide a later self-funding one.
          local share=direct and ledger.share(n.entity.get_recipe(),ing) or 0
          local limit=math.min(left,ledger.available(c,pass,share)*scale)
          local amount,unfunded
          if liquid then amount,unfunded=fluids(n,b,ing,limit)
          else amount,unfunded=items(n,b,ing,grade,recipe,q,limit) end
          if amount>0 then
            ledger.accept(c,pass,share,dest.id,amount/scale)
            pass.working[n.id]=true;pass.working[dest.id]=true
            c.sources[token]=n.id;left=left-amount
          elseif unfunded then
            pass.blocked=pass.blocked or {}
            pass.blocked[n.id]=true;pass.blocked[dest.id]=true
          end
        end
      end
    end
  end
  return left<ing.amount
end
local function turn(c,pass,n)
  local recipe,q=n.entity.get_recipe()
  if not recipe then return end
  local ingredients=recipe.ingredients
  local offset=n.ingredient or 0
  for k=1,#ingredients do
    local idx=(offset+k-1)%#ingredients+1
    if supply(c,pass,n,recipe,q,ingredients[idx],idx) then
      c.consumer=n.id;n.ingredient=idx
    end
    if pass.remaining<=0 then break end
  end
end
function dispatch.run(c,allowance)
  territory.audit(c)
  if not has_stock(c) then
    c.served=0
    if next(c.active) then tendrils.settle(c,{}) end
    return
  end
  local pass=ledger.begin(allowance)
  pass.working={}
  index(c,pass)
  local list=pass.consumers
  if next(pass.sources) then
    while pass.remaining>0 do
      -- Only a final stalled round proves a shortage. A later direct handoff
      -- can pay for earlier refusals, or another source can fill the input.
      pass.blocked=nil
      local old=pass.remaining
      local first=start(list,c.consumer)
      for offset=0,#list-1 do
        turn(c,pass,list[(first+offset-1)%#list+1])
        if pass.remaining<=0 then break end
      end
      if pass.remaining==old then break end
      pass.blocked=nil
    end
  end
  c.served=pass.count
  tendrils.settle(c,pass.working,pass.blocked)
end
return dispatch
