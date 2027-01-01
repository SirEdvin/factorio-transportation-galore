local ui=require('cargo-mimics.gui')
remote.add_interface('tg-test-ui',{
  view=function()
    local v=storage.mimics.views[1]
    if v then return v.root,v.picker and v.picker.root,v.wired,v.status.caption,v.priority and v.priority.caption end
  end,
  edit=function(element,name)
    ui.edit{element=element,name=name or defines.events.on_gui_click,player_index=1,button=defines.mouse_button_type.left}
    methods[#methods].load()
  end,
  closed=function() ui.closed{name=defines.events.on_gui_closed,player_index=1} end,
  walk=function(e) ui.open(game.get_player(1),e);methods[#methods].load() end
})