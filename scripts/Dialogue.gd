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
			"npc": "Neighbor1:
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
			"npc": "Neighbor1:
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
			"npc": "Neighbor1:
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
			"npc": "Neighbor2:
				Hey, new neighbour!
				Enjoying the party?",
			"player": "",
			"choices": [
				{
					"text": "Yes. Nobody suspects anything.",
					"suspicion": 10.0
				},
				{
					"text": "I think I am enjoying it correctly.",
					"suspicion": 5.0
				},
				{
					"text": "Yeah! Thanks for having me.",
					"suspicion": 0.0
				}
			]
		},
		{
			"npc": "Neighbor2:
				The music’s good, right?
				Do you dance?",
			"player": "",
			"choices": [
				{
					"text": "Only when nobody is watching.",
					"suspicion": 0.0
				},
				{
					"text": "I know the required movements.",
					"suspicion": 5.0
				},
				{
					"text": "This body has the wrong joints.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Neighbor2:
				Come on, show us a move!",
			"player": "",
			"choices": [
				{
					"text": "The last witness did not survive.",
					"suspicion": 10.0
				},
				{
					"text": "Maybe after another drink.",
					"suspicion": 0.0
				},
				{
					"text": "My dancing needs more testing.",
					"suspicion": 5.0
				}
			]
		},
	],
	#---------
	# The third conversation in scene 2. The guy has walked off and the second
	# neighbour has taken his place, so edit this to write the dialogue
	# between her and the player.
	#---------
	"neighbor3": [
		{
			"npc": "Neighbor3:
				We’re playing two truths and a lie.
				Tell me something about yourself!",
			"player": "",
			"choices": [
				{
					"text": "I practise smiling. I count my teeth. I love dancing.",
					"suspicion": 5.0
				},
				{
					"text": "I just moved in. I came alone. I love dancing.",
					"suspicion": 0.0
				},
				{
					"text": "I came from space. I stole this face. I love dancing.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Neighbor3:
				The dancing is the lie...?",
			"player": "",
			"choices": [
				{
					"text": "Bingo! You're good at this game.",
					"suspicion": 0.0
				},
				{
					"text": "Yes, I have not mastered knees.",
					"suspicion": 5.0
				},
				{
					"text": "Correct. The rest was a confession.",
					"suspicion": 10.0
				}
			]
		}
	],
	"scene3":[
		{
				"npc": "[Phone Ringing... Caller ID: Mom]\nThe phone on the table is vibrating.",
				"player": "Hello, Mom?"
		},
		{
			"npc": "Mom (On Phone):\n Sweetie! Did you finally finish\n unpacking at the new apartment?",
			"player":"",
			"choices": [
				{
				"text": "Yes, the previous occupant is stored away.",
				"suspicion": 10.0
				},
				{
					"text": "Almost done, just sorting out boxes.",
					"suspicion": 0.0
				},
				{
					"text": "I am inspecting the dwelling now.",
					"suspicion": 5.0
				}
			]
		},
		{
			"npc": "Mom (On Phone): \n You sound a little different today.\n Are you feeling okay?",
			"player":"",
			"choices":[
				{
					"text": "My vocal cords are still calibrating.",
					"suspicion": 10.0
				},
				{
					"text": "Just a bit tired from moving!",
					"suspicion": 0.0
				},
				{
					"text": "This human body is functioning well.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Mom (On Phone):\nRemember what you promised me\n before you moved out?",
			"player":"",
			"choices":[
				{
					"text": "To consume nutrients and rest properly.",
					"suspicion": 5.0
				},
				{
					"text": "To eat well and call you every week!",
					"suspicion": 0.0
				},
				{
					"text": "To spare your species from invasion.",
					"suspicion": 10.0
				}
			]
		},
		{
			"npc": "Mom (On Phone):\n Good! Take care of yourself.\n Love you, talk soon!",
			"player": "",
			"is_goodbye_choice": true,
			"choices":[
				{
					"text": "Love you too, Mom. Bye!",
					"suspicion": 5.0,
					"is_secret_code": false
				},
				{
					"text": "Goodbye, birth giver.",
					"suspicion": 10.0,
					"is_secret_code": false
				},
				{
					"text": "Don't let the bedbugs bite, Captain.",
					"suspicion": 0.0,
					"is_secret_code": true
				}
			]
		}
	]

}
var scene3_endings = {
	"reflex": {
		"prompt": "Sorry bad signal bye!",
		"duration": 8.5
	},
	"reflex_success": {
		"phone_text": "Hmm...that goodbye still felt\n kinda weird. I'll look into this later...",
		"reaction_text": "Lingering doubt...",
		"ending_text": "ENDING: UNFINISHED DOUBT\n you slipped past for now, but Mom's lingering doubt remains.\nImitation can mimic words never genuine care.\n Press [R] to Try Again."
	},
	"reflex_fail":{
		"phone_text": "That is NOT how you talk to me\nYou don't know what family means...",
		"reaction_text": "Caught!",
		"ending_text": "ENDING: CAUGHT IN THE ACT\nWords fail when panic takes over.\nReal connection cannot be faked in a hurry.\n Press [R] to Try Again."
	},
	"secret_code":{
		"phone_text": "Haha, alright Captain.\nSleep tight!",
		"reaction_text": "Secret code matched!",
		"ending_text":"ENDING: THE UNCOPYABLE BOND\nYou copied his face and voice, yet only a childhood code proved who he was. \nSome human bonds can never be replaced. \nPress [R] to Play Again."
	}
}
