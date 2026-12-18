var
{
	hostkey
	bannedkeys[]
	players[]
	playermobs[]
	CarIcon[]
	watchers[]
	waiting[]
	Cars[]
	Start[]
	maps[]
	CarList[]
	minrank = 1
	maxrank = 9
	maxcheck = 0
	maxlaps = 5
	countdown = 0
	mapname
	mapdesc
	mapangle
	maploaded = 0
	ticks = 0
	TrackScores/TS
	gamestarted = 0
	CarStats
	{
		MinCarStats
		MaxCarStats
		AvgCarStats
	}
}

turf
{
	introscreen
	{
		name = ""
		icon = 'rgintro.bmp'
		layer = FLY_LAYER
	}
}

proc
{
	GetCars()
	{
		var/list/L
		var/list/L2
		var/F
		var/mob/Car/C
		var/Cars = 0
		var
		{
			MaxSpeedStandard = 0
			MaxSpeedTurbo = 0
			MaxAccelStandard = 0
			MaxAccelTurbo = 0
			Brakes = 0
			Turning = 0
			FuelAccel = 0
			FuelTurbo = 0
		}

		MinCarStats = new ()
		MaxCarStats = new ()
		AvgCarStats = new ()

		MinCarStats.MaxSpeedStandard = 999999999999999999999
		MinCarStats.MaxSpeedTurbo = 999999999999999999999
		MinCarStats.MaxAccelStandard = 999999999999999999999
		MinCarStats.MaxAccelTurbo = 999999999999999999999
		MinCarStats.Brakes = 999999999999999999999
		MinCarStats.Turning = 999999999999999999999
		MinCarStats.FuelAccel = 999999999999999999999
		MinCarStats.FuelTurbo = 999999999999999999999

		L = flist("./cars/*.car")
		L2 = new /list()
		for(F in L)
			C = new /mob/Car(null,1)
			C.Load("./cars/[F]")
			C.filename = F
//			LoadGraphics(F)
//			world.log << "Loaded ./cars/[F]"
			if(C.rank >= minrank && C.rank <= maxrank)
				L2.Add(C)
				MaxSpeedStandard = C.maxvelocity
				if(MaxSpeedStandard < MinCarStats.MaxSpeedStandard)
					MinCarStats.MaxSpeedStandard = MaxSpeedStandard
				if(MaxSpeedStandard > MaxCarStats.MaxSpeedStandard)
					MaxCarStats.MaxSpeedStandard = MaxSpeedStandard
				AvgCarStats.MaxSpeedStandard += MaxSpeedStandard

				MaxSpeedTurbo = C.maxvelocity * C.turboboost
				if(MaxSpeedTurbo < MinCarStats.MaxSpeedTurbo)
					MinCarStats.MaxSpeedTurbo = MaxSpeedTurbo
				if(MaxSpeedTurbo > MaxCarStats.MaxSpeedTurbo)
					MaxCarStats.MaxSpeedTurbo = MaxSpeedTurbo
				AvgCarStats.MaxSpeedTurbo += MaxSpeedTurbo

				MaxAccelStandard = C.acceleration
				if(MaxAccelStandard < MinCarStats.MaxAccelStandard)
					MinCarStats.MaxAccelStandard = MaxAccelStandard
				if(MaxAccelStandard > MaxCarStats.MaxAccelStandard)
					MaxCarStats.MaxAccelStandard = MaxAccelStandard
				AvgCarStats.MaxAccelStandard += MaxAccelStandard

				MaxAccelTurbo = C.acceleration * C.turboboost
				if(MaxAccelTurbo < MinCarStats.MaxAccelTurbo)
					MinCarStats.MaxAccelTurbo = MaxAccelTurbo
				if(MaxAccelTurbo > MaxCarStats.MaxAccelTurbo)
					MaxCarStats.MaxAccelTurbo = MaxAccelTurbo
				AvgCarStats.MaxAccelTurbo += MaxAccelTurbo

				Brakes = C.brakes
				if(Brakes < MinCarStats.Brakes)
					MinCarStats.Brakes = Brakes
				if(Brakes > MaxCarStats.Brakes)
					MaxCarStats.Brakes = Brakes
				AvgCarStats.Brakes += Brakes

				Turning = C.turning
				if(Turning < MinCarStats.Turning)
					MinCarStats.Turning = Turning
				if(Turning > MaxCarStats.Turning)
					MaxCarStats.Turning = Turning
				AvgCarStats.Turning += Turning

				FuelAccel = C.maxfuel / 600
				if(FuelAccel < MinCarStats.FuelAccel)
					MinCarStats.FuelAccel = FuelAccel
				if(FuelAccel > MaxCarStats.FuelAccel)
					MaxCarStats.FuelAccel = FuelAccel
				AvgCarStats.FuelAccel += FuelAccel

				FuelTurbo = C.maxfuel / 600 / C.turbofuel
				if(FuelTurbo < MinCarStats.FuelTurbo)
					MinCarStats.FuelTurbo = FuelTurbo
				if(FuelTurbo > MaxCarStats.FuelTurbo)
					MaxCarStats.FuelTurbo = FuelTurbo
				AvgCarStats.FuelTurbo += FuelTurbo

				Cars++

		AvgCarStats.MaxSpeedStandard /= Cars
		AvgCarStats.MaxSpeedTurbo /= Cars
		AvgCarStats.MaxAccelStandard /= Cars
		AvgCarStats.MaxAccelTurbo /= Cars
		AvgCarStats.Brakes /= Cars
		AvgCarStats.Turning /= Cars
		AvgCarStats.FuelAccel /= Cars
		AvgCarStats.FuelTurbo /= Cars

		return L2
	}

	LoadGraphics(Car)
	{
		//var/savefile/S = new /savefile("cgraph.res")
		var/i
		var/icon/ni
		var/L[]
		var/mob/Car/C = new()
		if(CarIcon[Car])
			return
		else
/*			S[Car] >> numimages
			world << "[numimages]"
			if(numimages)
				world.log << "Graphics for [Car] have been found and are being loaded."
				sleep(1)
				S[Car] = new /list(NUM_IMAGES)
				L = new /list(NUM_IMAGES)
				for(i = 0; i < NUM_IMAGES; i++)
					S[Car] >> ni
					world << "\icon[ni]"
					L[i + 1] = ni

				CarIcon[Car] = L
			else*/
			C.Load("./cars/[Car]")
			L = new /list()
			CarIcon[Car] = L
			for(i = 0; i < NUM_IMAGES ; i++)
				ni = new /icon(C.icon)
				ni.Turn(i*360/NUM_IMAGES)
				L.Add(ni)

	}

	OutputRanks()
	{
		var/mob/Car/C
		var/mob/Car/C2
		var/i = 1
		var/j = 1
		world << "\b Ranking\b"
		world << "----------------------"
		for(i = 1; i < length(Cars) + 1; i++)
		{
			C = Cars[i]
			if(C)
				if(C.client)
					world << "\b [i]\th : [C.name]: [Ticks2Text(C.client.finishtime)]  \b"

			for(j = i + 1; j < length(Cars) + 1; j++)
			{
//				var/windif
//				var/scoredif
				C2 = Cars[j]
				if(!C2)
					continue
				if(!C)
					break
				if(!C2.client)
					continue
				if(!C.client)
					break
				if(C == C2)
					break

				CalcScore(C,C2,j-i)

/*				windif = j - i

				scoredif = C2.client.ranking - C.client.ranking
				if(C2.client.ranking * 2 > C.client.ranking)
					if(scoredif < 0)
						C.client.ranking += C2.client.ranking * 0.05
						C2.client.ranking -= C2.client.ranking * 0.05
					else
						C.client.ranking += C2.client.ranking * 0.05 * windif
						C2.client.ranking -= C2.client.ranking * 0.05 * windif*/

			}
		}
		for(i = 1; i < length(Cars) + 1; i++)
		{
			C = Cars[i]
			if(!C)
				continue
			if(!C.client)
				continue
			if(i == 1 && length(Cars) > 1)
				C.client.wins++
			C.client.ranking += length(Cars) - 1
			if(length(Cars) > 1)
				C.client.races++
		}

	}
/*
	CountCheckPoint()
	{
		var/turf/track/checkpoint/T
		for(T as turf in world)
			if(istype(T,/turf/track/checkpoint))
				world << "[maxcheck]:[T.checknum]"
				if(T.checknum > maxcheck)
					maxcheck = T.checknum
	}*/

	CheckForEnd()
	{
		var/mob/Car/C
		for(C in Cars)
			if(!C.won)
				return 0
		return 1
	}
	arctan(x)
	{
		return arcsin(sqrt(1-1/(x*x+1)))
	}

	SortCar()
	{
		if(length(Cars) < 2)
			return

		var/MaxCount = -1
		var/mob/Car/MaxRecord
		var/mob/Car/R
		var/NOPL[]
		var/T[]
		T = new /list()
		T = Cars.Copy()

		NOPL = new /list()
		while(length(T))
			for(R in T)
				if(R.lap*maxcheck + R.checkpoint > MaxCount)
					MaxCount = R.lap*maxcheck + R.checkpoint
					MaxRecord = R

			NOPL += MaxRecord
			MaxRecord.rrank = length(NOPL)
			T.Remove(MaxRecord)
			MaxCount = -1

		del(T)
		Cars = NOPL
	}
}

world
{
	hub = "Theodis.RacingGame"
	turf = /turf/grass/
	mob = /mob/Create/Join
	name = "Racing Game"
	status = "No Map Loaded"
	view = 8
	loop_checks = 0
	tick_lag = 2
	version = 10

	New()
	{
//		var/icon/ni
		CarIcon = new /list
		CarDesc = new /list
		Cars = new /list
		players = new /list
		playermobs = new /list
		watchers = new /list
		waiting = new /list
		bannedkeys = new /list
		PIcons = new /list

		DescFile = file2text(DESCFILE)
		var/savefile/S = new /savefile("banlist.dat")
		var/i
		var/j
		var/k

		InitTrigTables()
		S >> j
		for(i = 0; i < j;i++)
			S >> k
			bannedkeys.Add(k)
		// (world.view * 2 + 1) * (world.view * 2 + 1)
		for(i = 0; i < (world.view * 2 + 2) * 4; i++)
			for(j = 0; j < (world.view * 2 + 1) * 4; j++)
				PIcons += new /obj/PrevIcon(j,i)


/*		for(j = 1; j < NUM_CAR_IMAGES + 1; j++)
			for(i = 1; i < NUM_IMAGES + 1; i++)
				ni = new('car.dmi',"[j]")
				ni.Turn(i*360/NUM_IMAGES)
				CarIcon[j][i] = ni*/

		maps = GetMapHeaders()
		CarList = GetCars()

		spawn()
			MoveCars()

		return ..()
	}

	Del()
	{
		var/savefile/S = new /savefile("banlist.dat")
		//var/savefile/S2 = new /savefile("cgraph.res")

		var/i

		S << length(bannedkeys)
		for(i = 0; i < length(bannedkeys);i++)
			S << bannedkeys[i+1]

		return ..()
	}

	proc
	{
		Reset()
		{
			var/client/C
			var/mob/M
			watchers.Cut()
			waiting.Cut()

			world.mob = /mob/Create/Join
			gamestarted = 0

			for(C in players)
				C.Save()
				C.InitClient()
			for(M as mob in playermobs)
				if(!M.client)
					del(M)

			UnloadMap()
			maps = GetMapHeaders()
			CarList = GetCars()
		}

		MoveCars()
		{
			var/mob/Car/C
			var/client/Cl
			var/acceleration
			for(Cl in players)
				if(istype(Cl.mob, /mob/Create))
					if(Cl.mob:PC)
						Cl.mob:PC.Turn()
			ticks++
			for(C in Cars)
				/*(if(C.client)
					if(C.client.inactivity > 300  && !C.won)
						C.Giveup()*/
				C.DecVelocity(NoNeg(C.loc:friction - C.offroad))
				if(C.velocity <= 0)
					C.SetVelocity(0)
				if(C.won)
					C.Brake()
				if(ticks % UPDATE_TICK == 0)
					if(C.accelerating)
						acceleration = C.acceleration * UPDATE_TICK
						if(C.fuel > 0)
							if(C.turbo)
								if(C.velocity < C.maxvelocity * C.turboboost)
									if(acceleration + C.velocity < C.maxvelocity * C.turboboost)
										C.IncVelocity(acceleration * C.turboboost)
									else
										C.SetVelocity(C.maxvelocity * C.turboboost)
									C.fuel -= C.turbofuel * UPDATE_TICK
							else
								if(C.velocity < C.maxvelocity)
									if(acceleration + C.velocity < C.maxvelocity)
										C.IncVelocity(acceleration)
									else
										C.SetVelocity(C.maxvelocity)

								C.fuel -= 1 * UPDATE_TICK
						else
							if(C.velocity < 20)
								C.IncVelocity(acceleration)
					C.accelerating = 0
					C.turbo = 0

				else
					if(C.velocity > 0)
						if(C.fuel > 0.25)
							C.fuel -= 0.25
						else
							if(C.velocity > 20)
								C.velocity -= 1

				if(C.velocity > C.maxvelocity)
					C.velocity -= 1

				C.MoveS(Sin(C.angle) * C.velocity,Cos(C.angle) * C.velocity)
				if(C)
					C.GB.SetImage(C.fuel/C.maxfuel*100)

			spawn(1)
				MoveCars()
		}
	}
}


mob
{
	Login()
	{
		if(key in bannedkeys)
			src << "You have been banned."
			del(src)

		return ..()
	}

/*	Logout()
	{
		del(src)
		return ..()
	}*/

	animate_movement = 0

	Stat()
	{
		if(src == usr)
			statpanel("Credits")
			stat("Theodis", "The main and only programmer behind this project.  Also did a few maps.")
			stat("Spuzzum", "Spuzzum helped in testing the game early on and provided some maps.")
			stat("Nadrew", "Nadrew helped in testing the game early on and provided some maps.")
			stat("Foomer", "Foomer has been a very large contributor to this project, all the current car graphics, car stats, and most of the maps have been done by Foomer.  He has provided plenty of bug testing help and contributed a large amount of ideas.")

		return ..()
	}

	verb
	{/*
		Rotate()
		{
			var/i
			for(i = 1; i < NUM_IMAGES + 1; i++)
				icon = CarIcon[i]
				sleep(1)
			icon = CarIcon[1]
		}*/

		say(msg as text)
		{
			world << "\b[src]\b:[msg]"
		}
	}
}
