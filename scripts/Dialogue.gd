extends Node


var conversations = {
	"intro": [
		{
			"npc": "Whoa! How did you get
			 into my apartment?",
			"player": "Greetings human."
		},
		{
			"npc": "What are you? Is that a costume?",
			"player": "...yes"
		},
		{
			"npc": "Look, I only moved in yesterday.",
			"player": "I know"
		},
		{
			"npc": "Are you at the wrong apartment?",
			"player": "I was sent here"
		},
		{
			"npc": "Sent here? By who?",
			"player": "You are the perfect subject."
		},
		{
			"npc": "You're  not answering my question",
			"player": "This may hurt a little."
		},
		{
			"npc": "Ugh my head! What is happening?!",
			"player": "Good night."
		}
	],
	"scene1": [
		{
			"npc": "",
			"player": "",
			"clothing": [
				{"name": "Human mask", "good": true, "node": "HumanMask", "label": "LabelHumanMask"},
				{"name": "Sweater", "good": true, "node": "Shirt", "label": "LabelShirt"},
				{"name": "Pants", "good": true, "node": "Pants", "label": "LabelPants"},
				{"name": "Shoes", "good": true, "node": "Shoes", "label": "LabelShoes"},
				{"name": "Tentacle arms", "good": false, "node": "TentacleArms", "label": "LabelTentacleArms"},
				{"name": "Space helmet", "good": false, "node": "SpaceHelmet", "label": "LabelSpaceHelmet"},
			]
		}
	],
	"scene2": [
		{
			"npc": "Neighbor:
				Hi! You just moved in.
				How are you setting in?",
			"player": "The room is quiet."
		}
	],
	"scene3":[
		{
			"npc": "Barista:
				Larged iced Americano.
				Anything else?",
			"player": "sugar cubes only."
		}
	]

}
