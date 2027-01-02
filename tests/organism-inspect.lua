local observed=require('factory-organism.dispatch')
local calls={}
remote.add_interface('tg-organism-test',{
  watch_dispatch=function()
    local original=observed.run
    observed.run=function(c,allowance)
      calls[c.id]=(calls[c.id] or 0)+1
      return original(c,allowance)
    end
  end,
  passes=function(id) return calls[id] or 0 end,
  growth=function(id)
    local c=storage.organism.cores[id]
    local function stage(v)
      if not v then return 0 end
      assert(#v.pieces==math.ceil(v.stage/12))
      for i,o in ipairs(v.pieces) do
        assert(o.valid and o.sprite=='tg-organism-sprout-'..v.shape..'-'..math.min(v.stage,i*12))
      end
      return v.stage
    end
    local _,v=next(c.pending)
    local _,finished=next(c.veins)
    if finished then assert(finished.pieces[1].sprite=='tg-organism-vein') end
    return stage(c.shoot),stage(v),finished~=nil,c.tip and c.tip.shape
  end,
  branch=function(id)
    local c=storage.organism.owners[id]
    if not c then return end
    local a=c.nodes[id].branch
    assert(a.sprite.valid and a.sprite.color.a==1)
    return {parent=a.parent,mode=a.mode,rot=a.rot,frame=a.frame,sprite=a.sprite.sprite,
      red=a.sprite.color.r,changing=c.changing[id]~=nil}
  end,
  read=function(id)
    local s=storage.organism
    local c=s.cores[id]
    if not c then return end
    local members,turns={},{}
    for key,n in pairs(c.nodes) do
      if key~=id then assert(s.owners[key]==c);members[key]=n.kind end
      turns[key]=n.ingredient
    end
    for key,owner in pairs(s.owners) do assert(s.cores[owner.id]==owner and owner.nodes[key]) end
    local t=c.tip
    assert(c.heart.valid and c.heart.sprite=='tg-organism-heart-'..c.pose)
    return {heart=c.heart.sprite,growth=c.growth,transfer=c.transfer,served=c.served,members=members,elapsed=c.elapsed,budget=c.budget,consumer=c.consumer,
      target=t and t.target.id,steps=t and t.steps,paid=t and t.paid,turns=turns,sources=c.sources}
  end,
  set=function(id,key,value) storage.organism.cores[id].cfg[key]=value end,
  choices=function(id)
    local x=storage.organism.cores[id].cfg
    assert(x.enabled==nil and x.grow==nil)
    return x.run.right,x.expand.right
  end,
  -- Connect a silent bus to hold the selected condition. Removing the last
  -- wire resumes the core without clearing the saved circuit condition.
  hold=function(id,key,stop)
    local c=storage.organism.cores[id]
    if not stop then c.test_bus.destroy();c.test_bus=nil;return end
    c.cfg[key].enabled=true
    local e=c.entity;local p=e.position
    local bus=assert(e.surface.create_entity{name='constant-combinator',force=e.force,position={p.x,p.y-3}})
    local ids=defines.wire_connector_id
    assert(e.get_wire_connector(ids.combinator_input_red,true).connect_to(bus.get_wire_connector(ids.circuit_red,true)))
    c.test_bus=bus
  end,
  balance=function(id,transfer,growth)
    local c=storage.organism.cores[id];c.transfer=transfer;c.growth=growth
    c.transfer_error=0;c.growth_error=0
  end,
  interval=function(seconds) settings.global['tg-organism-interval']={value=seconds} end,
  owner=function(id) local c=storage.organism.owners[id];return c and c.id end
})
