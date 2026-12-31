extends RefCounted

const NAMES = ["Nila","Dev","Rafi","Asha","Tara","Imran","Leela","Kiran","Meera","Kabir","Noor","Rohan","Sana","Amal","Isha","Neil","Jaya","Om","Zoya","Veer","Pia","Hari","Mina","Ravi","Diya"]
const NEWS = {
	"redevelopment:community":"Arjun handed the garage keys to the neighborhood.",
	"redevelopment:corporate":"AION put its logo over Arjun's door.",
	"Workshop delivery":"The workshop sent another crate to Maya.",
	"Publish testimony":"Maya put the missing families on the evening broadcast.",
	"Protect identities":"Maya took the names off the tapes before releasing them.",
	"Fund workshop":"Arjun could finally pay the apprentices.",
	"Corporate contract":"Arjun signed the AION contract.",
	"Confess":"Alex admitted to building the memory purge.",
	"Conceal":"The inquiry ended without naming the engineer.",
	"Restore services":"The clinic lights came back before the vault did.",
	"Protect assets":"The vault had power while the clinic ran on batteries.",
	"Distribute authority":"Every district received its own ORIGIN key.",
	"Central control":"One person kept the only ORIGIN key.",
	"Public archive":"The archive opened its doors to everyone.",
	"Private empire":"The archive started charging us to see our own records.",
	"Preserve living memory":"Every family got a living copy of the city's memory.",
	"Seal the ledger":"The beacon closed the old archive for good.",
	"Night Shift":"The clinic kept its lights on all night.",
	"Paper Trail":"The cafe posted a paper copy of the lost register.",
	"The Missing Account":"People finally got their missing wages.",
	"Borrowed Time":"The apprentices reopened the garage.",
	"Open Signal":"The relay mesh came back online across north park.",
	"Last Lantern":"Repair crews relit the dark depot corridor.",
	"Quiet Ink":"Someone quietly returned the missing notebook to the archive."
}

static func words(person: Dictionary, offset: int) -> String:
	if person.memory.is_empty():
		if person.employed:
			return ["I'm on the early shift tomorrow.","I take the long way home past the garage.","I just finished work. Quiet day."][person.id % 3]
		return "I'm looking for work. The training office wants $30 up front."
	var memory: String = person.memory[person.memory.size()-1-posmod(offset,person.memory.size())]
	if memory == "training:placed":
		return "You paid for my training. I still keep that first pay slip."
	var key := memory.trim_prefix("heard:").get_slice(": ",1)
	if key.is_empty():
		key = memory.trim_prefix("heard:")
	var lead := "Word around here is this. " if memory.begins_with("heard:") else "I was there. "
	return lead + str(NEWS.get(key,"Something changed in the district."))

static func line(person: Dictionary, offset: int) -> String:
	var status := "Working" if person.employed else "Seeking work"
	var hint := " · G earlier news" if person.memory.size() > 1 else ""
	if not person.employed:
		hint += " · I sponsor training ($30)"
	return "%s · %s · Trust %d%s\n%s" % [NAMES[person.id],status,person.trust,hint,words(person,offset)]
