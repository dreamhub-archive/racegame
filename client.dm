client
{
	var
	{
		ranking = 0
		wins = 0
		races = 0
		winpercent = 0
		giveup = 0
		finishtime = 0
		host = 0
		Button/StartGameIc/Start
		Button/Host
		Button/Pick
		Button/Join
	}

	proc
	{
		Load()
		{
			var/savefile/s = new(".\\records\\[key].sav")
			s >> ranking
			if(!ranking)
				ranking = initial(ranking)
			s >> wins
			if(!wins)
				wins = 0
			s >> races
			if(!races)
				races = 0
			s >> giveup
			if(!giveup)
				giveup = 0

			if(races + wins)
				winpercent = round(wins / races * 100)
			else
				winpercent = 0

		}

		Save()
		{
			var/savefile/s = new(".\\records\\[key].sav")
			s << ranking
			s << wins
			s << races
			s << giveup
		}
	}

	New(TopicData)
	{
		InitClient()
		players += src
		src << "\b Welcome to Racing Game \b"
		world << "\green\b[key]\b logged in.\green"
//		LD = new(src)
//		LD.x = 0
//		LD.y = world.view * 2 + 1
//		LD.SetTime(world.realtime)

		return
	}

	proc
	{
	/*	UpdateTimer()
		{
			LD.SetTime(world.realtime - racetimestart)

			spawn(30)
				UpdateTimer()
		}*/

		InitClient()
		{
			Load()
			if(!gamestarted)
				if((!address) || length(players) == 0 || key == hostkey)
					host = 1
					mob = new /mob/Create/Host()
					mob.name = key
					mob:HostInit()
					hostkey = key
					//Start = new(src)

				else
					mob = new /mob/Create/Join()
					mob.name = key
				mob.loc = locate(9,9,1)
			else
				mob = new /mob/Watcher
				mob.name = key
				mob:Follow(Cars[1])
		}
	}

	Del()
	{
		Save()
		players -= src
		world << "\green\b[key]\b logged out.\green"
		return ..()
	}

	Northwest()
	{
		North()
		West()
	}

	Northeast()
	{
		North()
		East()
	}

	Southwest()
	{
		South()
		West()
	}
	Southeast()
	{
		South()
		East()
	}

	East()
	{
		if(istype(mob,/mob/Car))
			mob:Turn(0)
		else
			return ..()
	}

	West()
	{
		if(istype(mob,/mob/Car))
			mob:Turn(1)
		else
			return ..()
	}

	North()
	{
		if(istype(mob,/mob/Car))
			if(!mob:won && !countdown)
				mob:Accelerate()
		else
			return ..()
	}

	Center()
	{
		if(istype(mob,/mob/Car))
			if(!mob:won && !countdown)
				mob:Accelerate(1)
		else
			return ..()
	}

	South()
	{
		if(istype(mob,/mob/Car))
			mob:Brake()
		else
			return ..()
	}
}