-- Quantities here are traffic points: one item or 100 units of fluid.
local ledger={}

function ledger.begin(allowance)
  return {remaining=allowance,receivers={},count=0}
end

-- Slots have no craft history. Prorate the exclusion so splitting a stack or
-- pouring the same volume over several passes cannot change its reward.
local function counted(line)
  local ignored=line.ignored_by_stats or 0
  if ignored==0 then return 1 end
  local amount=line.amount or line.amount_min or 0
  if ignored>=amount then return 0 end
  return (amount-ignored)/amount
end

function ledger.share(recipe,ingredient)
  local share=counted(ingredient)
  if recipe and share>0 then
    for _,product in ipairs(recipe.products) do
      if product.type==ingredient.type and product.name==ingredient.name then
        share=math.min(share,counted(product))
      end
    end
  end
  return share
end

local function cost(share) return 1-4.4*share end

function ledger.available(core,pass,share)
  local debit=cost(share)
  if debit<=0 then return pass.remaining end
  return math.min(pass.remaining,core.transfer/debit)
end

-- Carry the low bits lost when adding small deliveries to large reserves.
-- Rounding the displayed value or adding an epsilon before floor would
-- also grant credit to genuinely short balances. Discard excess at caps.
local function add(balance,error,change,cap)
  local delta=change-(error or 0)
  local total=balance+delta
  if total<=0 then return 0,0 end
  if total>=cap then return cap,0 end
  return total,(total-balance)-delta
end

-- Charge all accepted traffic, including excluded products and storage.
function ledger.accept(core,pass,share,receiver,amount)
  if amount==0 then return end
  pass.remaining,pass.error=add(pass.remaining,pass.error,-amount,math.huge)
  core.transfer,core.transfer_error=add(core.transfer,core.transfer_error,-cost(share)*amount,10000)
  if share>0 then
    core.growth,core.growth_error=add(core.growth,core.growth_error,share*amount,200)
  end
  if not pass.receivers[receiver] then
    pass.receivers[receiver]=true
    pass.count=pass.count+1
  end
end

return ledger
