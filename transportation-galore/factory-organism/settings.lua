local cfg={name='tg-factory-organism',enabled=settings.startup['tg-enable-factory-organism'].value}
cfg.levels={metabolism={30,60,120,240},growth={1,2,4}}
function cfg.tech(branch,level) return 'tg-organism-'..branch..'-'..level end
function cfg.rate(force,branch)
  local levels=cfg.levels[branch]
  for i=#levels,2,-1 do
    if force.technologies[cfg.tech(branch,i-1)].researched then return levels[i] end
  end
  return levels[1]
end
return cfg
