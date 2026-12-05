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
			"player": "...yes."
		},
		{
			"npc": "Look, I only moved in yesterday.",
			"player": "I know."
		},
		{
			"npc": "Are you at the wrong apartment?",
			"player": "I was sent here."
		},
		{
			"npc": "Sent here? By who?",
			"player": "You are the perfect subject."
		},
		{
			"npc": "You're not answering my question.",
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
			Oh, you must be the new guy!
			How are you settling in?",
			"player": "",
			"choices": [
				{
					"text": "The walls are comforting.",
					"suspicion": 5.0
				},
				{
					"text": "Pretty well, thanks.",
					"suspicion": 0.0
				},
				{
					"text": "Your planet suits me.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Neighbor:
			Moving is exhausting...
			Did anyone help you?",
			"player": "",
			"choices": [
				{
					"text": "Nope, just me this time.",
					"suspicion": 0.0
				},
				{
					"text": "I prefer no witnesses.",
					"suspicion": 5.0
				},
				{
					"text": "The human resisted.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Neighbor:
			Well, make yourself at home here!",
			"player": "",
			"choices": [
				{
					"text": "Can't wait to make this my home.",
					"suspicion": 5.0
				},
				{
					"text": "Thanks, will do!",
					"suspicion": 0.0
				},
				{
					"text": "Soon.",
					"suspicion": 10.0
				}
			]
		}
	],
	#---------
	# The second conversation in scene 2. The neighbour has walked off and
	# the guy has taken her place, so edit this to write the dialogue between
	# the guy and the player.
	#---------
	"neighbor2": [
		{
			"npc": "Guy:
				Hey, new neighbour! I didn't see you earlier.",
			"player": "",
			"choices": [
				{
					"text": "Nice to meet you.",
					"suspicion": 0.0
				},
				{
					"text": "I was busy unpacking.",
					"suspicion": 0.0
				},
				{
					"text": "Who are you?",
					"suspicion": 5.0
				}
			]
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
