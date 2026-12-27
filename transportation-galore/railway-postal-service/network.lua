local net = {}

function net.scope(force, surface)
  local scopes = storage.postal.scopes
  local key = force.index..':'..surface.index
  -- Indices may be reused after a force merge or surface deletion.
  if not scopes[key] or scopes[key].force~=force or scopes[key].surface~=surface then
    scopes[key] = {force=force, surface=surface, addresses={}, routes={}, wagons={}}
  end
  return scopes[key]
end

function net.valid(name)
  return type(name)=='string' and #name <= 200 and name:find('%S') and not name:find('[%c%[%]]')
end

function net.named(list, name)
  for _, entry in ipairs(list) do if entry.name == name then return entry end end
end

function net.add(list, name)
  local entry = {name=name, id=#list+1, members={}, count=0}
  list[entry.id] = entry
  return entry
end

local function address(scope, name)
  return net.named(scope.addresses, name) or net.add(scope.addresses, name)
end

local function equivalent(a, b)
  for k in pairs(a) do if not b[k] then return false end end
  for k in pairs(b) do if not a[k] then return false end end
  return true
end

local function import_route(scope, tag)
  if type(tag.route)~='string' or not net.valid((tag.route:gsub(' %(%d+%)$','')))
    or #tag.route>224 or type(tag.addresses) ~= 'table' then return end
  local length = 0
  for i, name in pairs(tag.addresses) do
    if type(i) ~= 'number' or i < 1 or i%1 ~= 0 or not net.valid(name) then return end
    length = length + 1
  end
  local members = {}
  for i=1,length do if not tag.addresses[i] then return end end
  for _, name in ipairs(tag.addresses) do members[address(scope, name).id] = true end
  local route = net.named(scope.routes, tag.route)
  if route and equivalent(route.members, members) then return route end
  local name = tag.route
  if route then
    local prefix = name..' ('
    for _, copy in ipairs(scope.routes) do
      if copy.name:sub(1,#prefix)==prefix and copy.name:sub(#prefix+1):match('^%d+%)$')
        and equivalent(copy.members, members) then return copy end
    end
    local i = 2
    while net.named(scope.routes, prefix..i..')') do i = i+1 end
    name = prefix..i..')'
  end
  route = net.add(scope.routes, name)
  route.members = members
  return route
end

function net.settings(tag)
  if type(tag) ~= 'table' or (tag.mode ~= 'send' and tag.mode ~= 'receive')
    or (tag.address ~= nil and not net.valid(tag.address))
    or (tag.filter ~= nil and (type(tag.filter) ~= 'string' or not prototypes.item[tag.filter]))
    or (tag.high ~= nil and type(tag.high) ~= 'boolean')
    or (tag.green ~= nil and type(tag.green) ~= 'boolean') then return end
  return tag
end

function net.export(n)
  if n.rack then
    if not n.route then return end
    local names = {}
    for id in pairs(n.route.members) do names[#names+1] = n.scope.addresses[id].name end
    return {route=n.route.name, addresses=names}
  end
  return {mode=n.mode, address=n.address and n.address.name, filter=n.filter, high=n.high, green=n.green}
end

function net.assign(n, entry)
  n.settings_revision = (n.settings_revision or 0)+1
  local old = n.route or (n.mode=='receive' and n.address)
  if old then old.count = old.count-1 end
  if n.rack then
    n.route = entry
  else
    n.mode, n.high, n.filter, n.green = entry.mode, entry.high, entry.filter, entry.green
    n.address = entry.address and address(n.scope, entry.address)
    entry = n.mode=='receive' and n.address
  end
  if entry then entry.count = entry.count+1 end
end

function net.import(w, tag)
  local route = type(tag)=='table' and import_route(w.scope, tag) or nil
  net.assign(w, route)
end

function net.covered(w, addr)
  return addr and w.route and w.route.members[addr.id]
end

function net.problem(w, addr)
  if not net.covered(w, addr) then return 'uncovered' end
  if addr.count == 0 then return 'missing' end
end

local icon = {type='item', name='tg-postal-rack-kit'}
function net.alert(w, player)
  if w.warning and w.entity.valid and player.force == w.entity.force then
    player.add_custom_alert(w.entity, icon, w.warning, true)
  end
end

function net.warn(w, removing)
  local p, warning = storage.postal
  if not removing and p.enabled and w.entity.valid and w.rack.valid then
    for i=1,4 do
      local addr = w.mail[i]
      local reason = addr and net.problem(w, addr)
      if reason and w.slots[i].valid_for_read then
        local line = {'tg-postal.'..reason, addr.name}
        warning = warning and {'',warning,'\n',line} or line
      end
    end
  end
  if not (warning or w.warning) then return end
  p.alerts[w.id], w.warning = warning and w, warning
  if not w.entity.valid then return end
  for _, player in pairs(game.connected_players) do
    player.remove_alert{type=defines.alert_type.custom, entity=w.entity, icon=icon}
    net.alert(w, player)
  end
end

function net.refresh(scope)
  for _, w in pairs(scope.wagons) do net.warn(w) end
end

return net
