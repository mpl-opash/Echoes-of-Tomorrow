extends SceneTree
const Campaign = preload("res://game/campaign.gd")
const State = preload("res://game/world_state.gd")
const City = preload("res://game/city_sim.gd")
func _initialize() -> void:
 var campaign = Campaign.new()
 var state = State.new()
 var city = City.new()
 state.cash = 500
 for i in range(6):
  assert(not campaign.select(0,state,city))
  for task in Campaign.OPS[i]:
   var before = campaign.step
   campaign.investigate(task[1],not task[2],task[3],0,state)
   campaign.investigate(task[1],task[2],not task[3],0,state)
   campaign.investigate(task[1]+Vector3.RIGHT*8,task[2],task[3],0,state)
   if task[3]:
    campaign.investigate(task[1],task[2],true,5,state)
   assert(campaign.step == before)
   campaign.investigate(task[1],task[2],task[3],0,state)
   assert(campaign.step == before+1)
   assert(state.events.back() == "operation:"+task[0])
  if not campaign.select(0,state,city):
   quit(1)
   return
 var restored = Campaign.new()
 if not campaign.complete() or campaign.ending() != "The Architect" or not restored.restore(campaign.choices) or restored.ending() != campaign.ending() or campaign.select(0,state,city):
  quit(1)
  return
 print("Campaign test passed")
 quit(0)
