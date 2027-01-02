class_name Bildrolle
# Neunzehn Bilder, die der Maler aus der Rolle geschnitten hat. Sie liegen hinter Dingen, die man zerschlagen kann. [Kennung, Name, was auf der Rueckseite steht, wo es liegt]
const ALLE := [
	["bogen", "The Broken Bows", "I painted an archery feast. Then I ran out of targets, so I painted them men.", "the Courtyards"],
	["garten", "Her Garden", "She asked me for a garden where nothing falls. I forgot, and painted autumn.", "the Courtyards"],
	["tor", "One Gate", "I gave the gate a keeper because a gate alone looked lonely.", "the Courtyards"],
	["fuchs", "The First Fox", "First try. Too sad around the eyes. Put it away, do not throw it away.", "the Courtyards"],
	["fluss", "High Water", "I knocked over the water bowl. I told everyone it was a flood.", "the Drowned Village"],
	["glocke", "What Tolls", "They rang it to warn the others. So I could not bring myself to paint the silence.", "the Drowned Village"],
	["steg", "The Last Boat", "I left the boat out. I noticed when I had already painted them waiting.", "the Drowned Village"],
	["schnee", "White on White", "No ink left for the mountains. I told myself it was snow.", "the White Pass"],
	["wolf", "The Pack", "Wolves are only people who were cold for too long.", "the White Pass"],
	["zwilling", "The Other Half", "Two foxes from one brushstroke. I only had ink for one.", "the White Pass"],
	["faden", "Strings", "My hand shook that winter. I drew strings on everyone, so it would look intended.", "the Shadow Theatre"],
	["maske", "An Empty Seat", "The best place in the house. I kept it for myself and never came.", "the Shadow Theatre"],
	["licht", "One Lamp", "With one lamp you can make a hundred enemies. Just move your hand.", "the Shadow Theatre"],
	["shogun", "He Understood", "He looked up at me today. Out of the picture. He put his hand on his sword.", "the Unpainted"],
	["rot", "The Red", "The black was gone. I still had my hands.", "the Unpainted"],
	["pinsel", "For Whoever Comes", "If you can read this you are holding it up yourself. Good. Then you have hands.", "the Unpainted"],
	["regal", "Everything I Kept", "I never threw one away. I only said so, and had them carried down here.", "the Burning Library"],
	["lampen", "Reading Hour", "I gave them lamps to read by. I should have given them water.", "the Burning Library"],
	["ofen", "The Cold Winter", "That winter I burned the bad ones to keep my hands warm. They were the best I ever made.", "the Burning Library"],
	["hofstaat", "Forty Courtiers", "I was paid for forty faces. I painted one, and carved it forty times.", "the Court of Masks"],
	["ankleide", "Before the Audience", "He would not let me see him without one. I drew what I saw.", "the Court of Masks"],
	["thron", "A Seat for Someone", "They asked who sits there. I said I would add him later.", "the Court of Masks"],
	["ebbe", "Low Water", "I left the sea out to dry. When I came back it had filled the page.", "the Ink Sea"],
	["flotte", "Forty Boats", "I tied them together so none would drift off the paper.", "the Ink Sea"],
	["fergmann", "The Fare", "I gave him a lantern instead of a face. It seemed kinder in the dark.", "the Ink Sea"]]
static var _t := {}
static func textur(i: int) -> Texture2D:
	var n: String = ALLE[i][0]; if not _t.has(n): var p := "res://texturen/rolle_%s.jpg" % n; _t[n] = load(p) if ResourceLoader.exists(p) else Bilder.hol("papier")
	return _t[n]
static func wo(i: int, gebiet: int) -> bool: return str(ALLE[i][3]) == ["the Courtyards", "the Drowned Village", "the White Pass", "the Shadow Theatre", "the Unpainted", "the Burning Library", "the Court of Masks", "the Ink Sea"][gebiet]
# Welches Bild fehlt in diesem Gebiet noch?
static func fehlt(gebiet: int) -> Array[int]:
	var r: Array[int] = []; for i in ALLE.size(): if wo(i, gebiet) and not Werk.bilder.has(ALLE[i][0]): r.append(i)
	return r
