-- Warm server only: player clicks are checked separately in the client.
remote.add_interface('tg-flume-test',{change=function(entity)
  local n=storage.flumes.nodes[entity.unit_number]
  local function totals()
    local sum,covered,partial=0,0,0
    for _,v in ipairs(n.group.nodes) do
      sum=sum+v.fill
      if v.role=='covered' then covered=covered+v.fill end
      if v.fill<4 then partial=partial+v.fill end
      assert((v.fill>0)==(v.fluid~=nil))
    end
    return sum,covered,partial
  end
  local sum,covered,partial=totals()
  assert(sum==96+87.25 and covered==8 and partial==3.25,serpent.line{sum,covered,partial})
  net.select(n,'lubricant')
  assert(n.mode=='water' and totals()==sum)
  net.flush(n)
  assert(totals()==0 and not n.mode)
  net.select(n,'lubricant')
  assert(n.mode=='lubricant')
  listen()
  log('TG_FLUSH '..sum..' covered='..covered..' partial='..partial)
end})
