extends RefCounted
# Authored campaign: 7 chapters, 14 field operations, 7 endings.
const CHAPTERS = [
 {"title":"The Forgotten City","location":Vector3(20,0,25),"brief":"Maya found erased citizens. Publish their testimony or protect their identities?","choices":["Publish testimony","Protect identities"],"trust":[15,5],"cash":[0,40]},
 {"title":"The Rise","location":Vector3(-12,0,-5),"brief":"Arjun needs a partner. Fund his workshop or accept a corporate contract?","choices":["Fund workshop","Corporate contract"],"trust":[15,-10],"cash":[-50,150]},
 {"title":"The Truth","location":Vector3(22,0,-34),"brief":"The archive proves you helped build ORIGIN. Confess or conceal your role?","choices":["Confess","Conceal"],"trust":[20,-15],"cash":[0,50]},
 {"title":"The Broken World","location":Vector3(-35,0,25),"brief":"A blackout threatens the district. Restore public services or protect AION assets?","choices":["Restore services","Protect assets"],"trust":[20,-10],"cash":[0,100]},
 {"title":"The Future You Choose","location":Vector3(20,0,25),"brief":"ORIGIN awaits your decision. Distribute its authority or retain central control?","choices":["Distribute authority","Central control"],"trust":[25,-20],"cash":[0,200]},
 {"title":"The Next Generation","location":Vector3(-12,0,-5),"brief":"Twenty years later, decide what your successor inherits: a public archive or a private empire.","choices":["Public archive","Private empire"],"trust":[10,-5],"cash":[0,100]},
 {"title":"The Echo After","location":Vector3(0,0,-58),"brief":"At the dawn beacon, decide the final legacy: preserve living memory or seal the ledger.","choices":["Preserve living memory","Seal the ledger"],"trust":[20,-10],"cash":[0,100]}
]
var index: int = 0
var choices: Array = []

func complete() -> bool:
 return index >= CHAPTERS.size()

func current() -> Dictionary:
 return {} if complete() else CHAPTERS[index]

func select(option: int, state, city) -> bool:
 if complete() or pending() or option < 0 or option > 1:
  return false
 var chapter = current()
 if state.cash + chapter.cash[option] < 0:
  return false
 state.cash += chapter.cash[option]
 state.trust += chapter.trust[option]
 var event = chapter.title + ": " + chapter.choices[option]
 state.events.append(event)
 city.witness(event,chapter.trust[option])
 choices.append(option)
 index += 1
 step = 0
 return true

func ending() -> String:
 if choices.size() < 6:
  return "Unwritten"
 if choices.size() == 6:
  if choices[4] == 0:
   return "The Architect" if choices.count(0) >= 4 else "The Liberator"
  return "The Emperor" if choices[5] == 1 else "The Ordinary Life"
 if choices[4] == 0:
  if choices[6] == 1:
   return "The Forgotten"
  if choices.count(0) == 7:
   return "The New Civilization"
  return "The Architect" if choices.count(0) >= 4 else "The Liberator"
 if choices[6] == 1:
  return "The Emperor" if choices[5] == 1 else "The Collapse"
 return "The Ordinary Life"

func restore(data: Variant) -> bool:
 if not data is Array or data.size() > CHAPTERS.size():
  return false
 for option in data:
  if option != 0 and option != 1:
   return false
 choices = []
 for option in data:
  choices.append(int(option))
 index = choices.size()
 step = 0
 return true

func epilogue() -> String:
 match ending():
  "The Architect":
   return "Arjun opens the workshop at dawn. On the wall hangs the first city budget anyone can edit. Your name is on the repair roster."
  "The Liberator":
   return "Maya broadcasts the keys to ORIGIN. By sunrise every district has its own copy. The first vote is whether to keep you in charge."
  "The Emperor":
   return "Your successor takes the master key. At midnight your own name vanishes from the archive. You taught the machine how."
  "The Ordinary Life":
   return "The archive goes public. You give up your seat and take the morning shift at the garage. For once, tomorrow is a blank page."
  "The New Civilization":
   return "Nova Meridian writes its charter in the open. Every resident carries a shared copy of tomorrow."
  "The Collapse":
   return "When the vault failed, the city fell silent. Only small crews kept the lights alive block by block."
  "The Forgotten":
   return "You sealed every record, including your own. The city wakes to peace without knowing who paid for it."
 return ""

# Each operation has a stable save ID, site, required year, travel mode and finding.
const OPS = [
 [
  ["roll",Vector3(49,0,-12),true,false,"Read the archive memorial","Maya's name is on the wall. She died twenty years after the city deleted her."],
  ["ledger",Vector3(49,0,-12),false,false,"Copy the original register","A nurse signed every missing birth certificate. Her testimony is still on tape."]
 ],
 [
  ["battery",Vector3(40,0,-23),false,true,"Load workshop cells","Arjun radios in. Keep the cells in your car until you reach the garage road."],
  ["shipment",Vector3(-12,0,0),false,true,"Deliver the cells","The crates bear your old employee number. AION has been paying for the workshop."]
 ],
 [
  ["voice",Vector3(-49,0,-12),false,false,"Find the cafe recording","A voice on the tape says, 'Erase the operator first.' It sounds like you."],
  ["signature",Vector3(49,0,-12),true,false,"Match the archived voice","Match confirmed. Alex Vale designed the memory purge and volunteered for its first trial."]
 ],
 [
  ["clinic",Vector3(-49,0,12),true,false,"Inspect the silent clinic","The backup generator ran for eleven minutes. AION diverted its last charge."],
  ["relay",Vector3(-49,0,12),false,false,"Bypass the clinic relay","The ward lights return. One remaining feed can power the neighborhood or the AION vault."]
 ],
 [
  ["key_west",Vector3(-20,0,40),false,true,"Pair the west transmitter","West key accepted. Drive the receiver along the south road to complete the link."],
  ["key_east",Vector3(20,0,40),true,true,"Receive the east signal","The reply arrives twenty years early. ORIGIN has handed you its only administrator key."]
 ],
 [
  ["letter",Vector3(20,0,25),false,false,"Seal Maya's letter","Maya writes a single question. Who gets to correct the record when we are gone?"],
  ["reply",Vector3(20,0,25),true,false,"Read your successor's reply","Your successor has left the envelope open. Inside is a blank page and your garage key."]
 ],
 [
  ["monument",Vector3(0,0,-58),true,false,"Inspect the meridian monument","In 2065 the monument hums with names saved across both timelines."],
  ["beacon",Vector3(16,0,-58),false,false,"Align the dawn beacon","The dawn beacon locks onto Nova Meridian. One final choice decides who remembers."]
 ]
]
var step := 0
var last_op_id := ""

func pending() -> bool:
 return not complete() and step < OPS[index].size()

func target() -> Vector3:
 if complete():
  return Vector3.ZERO
 return OPS[index][step][1] if pending() else current().location

func instruction(echo: bool) -> String:
 if not pending():
  return ""
 var task: Array = OPS[index][step]
 var mode := "park car" if task[3] else "on foot"
 var year := "2065" if task[2] else "2045"
 return "%s · %s%s · %s · E" % [task[4], "" if task[2] == echo else "Y → ",year,mode]

func investigate(pos: Vector3, echo: bool, driving: bool, speed: float, state) -> String:
 last_op_id = ""
 if not pending():
  return ""
 var task: Array = OPS[index][step]
 if pos.distance_to(target()) >= 4.0 or echo != task[2] or driving != task[3]:
  return instruction(echo)
 if driving and absf(speed) > 0.5:
  return "Hold Space to stop the car before transferring."
 last_op_id = str(task[0])
 state.events.append("operation:" + last_op_id)
 step += 1
 return task[5]

func restore_step(value: Variant) -> bool:
 if not (value is int or value is float) or value < 0 or value > (0 if complete() else OPS[index].size()) or int(value) != value:
  return false
 step = int(value)
 return true

func case_notes() -> String:
 var lines := PackedStringArray()
 for chapter in range(OPS.size()):
  if chapter > index:
   break
  for i in range(OPS[chapter].size()):
   if chapter == index and i >= step:
    break
   var task: Array = OPS[chapter][i]
   lines.append(str(task[4]) + "  /  " + str(task[5]))
 if lines.is_empty():
  return "No evidence collected. Follow the gold marker."
 return "\n".join(lines.slice(maxi(0,lines.size()-2)))

func needs_car() -> bool:
 return pending() and OPS[index][step][3]
