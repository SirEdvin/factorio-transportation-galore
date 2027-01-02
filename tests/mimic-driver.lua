-- Appended to the disposable control script only. Exercise the same entry points as player edits.
local commands=require('on-command-completed')
local route=require('cargo-mimics.route')
local signals=require('cargo-mimics.signals')
local cargo=require('cargo-mimics.cargo')
local move,refused=cargo.move,false
local function node(e) return assert(storage.mimics.objects[e.unit_number],e.name) end
local function visit(id) return assert(storage.mimics.visitors[id]) end
local function refresh() methods[#methods].load() end
remote.add_interface('tg-mimic-test',{
  export=write_blueprint,
  stale=function(unit) route.completed{unit_number=unit,tick=game.tick,result=defines.behavior_result.success} end,
  settings=function(e) local b=node(e);return b.name,b.cfg end,
  refuse=function(id,name)
    local v=visit(id);local original=v.entity
    cargo.move=function(src,dst)
      assert(src==v.inv and dst.is_empty() and dst[48].set_stack{name='stone'})
      assert(not move(src,dst) and dst[48].name=='stone');dst[48].clear();return false
    end
    assert(route.order(v,name));cargo.move=move
    assert(v.entity==original and not v.leg and not v.pack and v.status=='waiting')
  end,
  block_landing=function(id)
    local v=visit(id);assert(v.pack)
    cargo.move=function(src,dst)
      if src~=v.inv then return move(src,dst) end
      assert(dst.is_empty() and dst[48].set_stack{name='stone'})
      assert(not move(src,dst) and v.leg.bay.claim==v.leg and src[48].count==17)
      dst[48].clear();refused=true;cargo.move=move;return false
    end
  end,
  refused=function() return refused end,
  name=function(e,name,cfg) route.update(node(e),name,cfg);refresh() end,
  visitor=function(e) return node(e).id end,
  dormant=function()
    local g=storage.mimics
    return not (next(g.observe) or next(g.moving) or next(g.views) or next(g.report) or next(g.recover)
      or commands.listening('mimics') or script.get_event_handler(defines.events.on_tick))
  end,
  send=function(id,name) assert(route.order(visit(id),name));refresh() end,
  mode=function(id,auto) route.mode(visit(id),auto);refresh() end,
  program=function(id,rows) route.program(visit(id),rows);refresh() end,
  state=function(id)
    local v=visit(id)
    return {entity=v.entity,bay=v.bay and v.bay.entity,target=v.target,booked=v.leg and v.leg.bay.entity,
      status=v.status,auto=v.auto,pack=v.pack,winner=v.winner,rows=v.rows,due=v.due}
  end,
  value=function(e,s)
    local b=node(e);local wired=signals.wired(b)
    return signals.read(b,s,wired),wired
  end,
  listeners=function()
    local a,b=commands.listening('biters'),commands.listening('mimics')
    assert(a==(next(storage.colony.moving)~=nil))
    assert(b==(next(storage.mimics.moving)~=nil and settings.startup['tg-enable-cargo-mimics'].value))
    assert((a or b)==(script.get_event_handler(defines.events.on_ai_command_completed)~=nil))
    return a,b
  end
})
