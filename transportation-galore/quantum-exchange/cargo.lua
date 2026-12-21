local cargo={}

function cargo.capacity(inv)
  return inv.valid and #inv==8 and inv.max_weight==1000000 and inv.weight>0 and inv.weight<=inv.max_weight
end

function cargo.balanced(a,b)
  return 10*math.min(a,b)>=9*math.max(a,b)
end

-- Only swap into empty slots. Even a partially completed leg fits its destination.
function cargo.exchange(a,b)
  if a==b or not cargo.capacity(a) or not cargo.capacity(b) or not cargo.balanced(a.weight,b.weight) then return false end
  local wa,wb=a.weight,b.weight
  local stage=game.create_inventory(#a)
  assert(#stage==#a and stage.is_empty())
  local undo={}
  local function move(src,dst)
    for i=1,#src do
      local from,to=src[i],dst[i]
      if from.valid_for_read then
        if to.valid_for_read then return false end
        local ok,moved=pcall(to.swap_stack,from)
        if not ok or not moved then return false end
        undo[#undo+1]={from,to}
      end
    end
    return src.is_empty()
  end
  local done=move(a,stage) and move(b,a) and move(stage,b) and a.weight==wb and b.weight==wa
  if not done then
    for i=#undo,1,-1 do
      local from,to=undo[i][1],undo[i][2]
      assert(not from.valid_for_read and to.valid_for_read and from.swap_stack(to) and from.valid_for_read and not to.valid_for_read)
    end
    assert(a.weight==wa and b.weight==wb)
  end
  assert(stage.is_empty())
  stage.destroy()
  return done
end
return cargo
