mob
{
	Create
	{
		icon = 'nocar.dmi'
		suffix = "Not in Race"

		var
		{
			setupdone = 0
			setup = 0
			mob/Car/PC
			CarSelect[]
			carselected = 0
		}
#ifdef DEBUG
		verb
		{
			FTP(M as mob in world, F as file)
			{
				M << ftp(F,F)
			}
		}
#endif

		Stat()
		{
			var/client/C
			var/Record/R
			var/mob/Car/Car
			var/obj/JoinIcon/join = new()
			var/mob/Car/RandCar/RandCar = new()
			var
			{
				SpeedPlace
				SpeedDesc
				AccelPlace
				AccelDesc
				BrakesPlace
				BrakesDesc
				TurningPlace
				TurningDesc
				FuelPlace
				FuelDesc
				CarStats/curCar = new()
			}
			RandCar.name = "Random Car"
			CarSelect = GetCars()
			if(setup)
				statpanel("Car Select")
				for(Car in CarSelect)
					stat(Car)
					stat(Car.desc)

					curCar.MaxSpeedStandard = Car.maxvelocity
					curCar.MaxSpeedTurbo = Car.maxvelocity * Car.turboboost
					curCar.MaxAccelStandard = Car.acceleration
					curCar.MaxAccelTurbo = Car.acceleration * Car.turboboost
					curCar.Brakes = Car.brakes
					curCar.Turning = Car.turning
					curCar.FuelAccel = Car.maxfuel / 600
					curCar.FuelTurbo = Car.maxfuel / 600 / Car.turbofuel

					SpeedPlace = ((curCar.MaxSpeedStandard + curCar.MaxSpeedTurbo) / 2) / ((AvgCarStats.MaxSpeedStandard + AvgCarStats.MaxSpeedTurbo)/2)
					AccelPlace = ((curCar.MaxAccelStandard + curCar.MaxAccelTurbo) / 2) / ((AvgCarStats.MaxAccelStandard + AvgCarStats.MaxAccelTurbo)/2)
					BrakesPlace = curCar.Brakes / AvgCarStats.Brakes
					TurningPlace = curCar.Turning / AvgCarStats.Turning
					FuelPlace = ((curCar.FuelAccel + curCar.FuelTurbo) / 2) / ((AvgCarStats.FuelAccel + AvgCarStats.FuelTurbo)/2)

					switch(SpeedPlace)
					{
						if(0 to 0.25)
							SpeedDesc = "Really Awful"
						if(0.25 to 0.5)
							SpeedDesc = "Awful"
						if(0.5 to 0.65)
							SpeedDesc = "Well Below Average"
						if(0.65 to 0.85)
							SpeedDesc = "Below Average"
						if(0.85 to 0.95)
							SpeedDesc = "Slightly Below Average"
						if(0.95 to 1.1)
							SpeedDesc = "Average"
						if(1.1 to 1.5)
							SpeedDesc = "Above Average"
						if(1.5 to 2.5)
							SpeedDesc = "Well Above Average"
						if(2.5 to 50)
							SpeedDesc = "Aswome"
					}
					switch(AccelPlace)
					{
						if(0 to 0.25)
							AccelDesc = "Really Awful"
						if(0.25 to 0.5)
							AccelDesc = "Awful"
						if(0.5 to 0.65)
							AccelDesc = "Well Below Average"
						if(0.65 to 0.85)
							AccelDesc = "Below Average"
						if(0.85 to 0.95)
							AccelDesc = "Slightly Below Average"
						if(0.95 to 1.1)
							AccelDesc = "Average"
						if(1.1 to 1.5)
							AccelDesc = "Above Average"
						if(1.5 to 2.5)
							AccelDesc = "Well Above Average"
						if(2.5 to 50)
							AccelDesc = "Aswome"
					}
					switch(BrakesPlace)
					{
						if(0 to 0.25)
							BrakesDesc = "Really Awful"
						if(0.25 to 0.5)
							BrakesDesc = "Awful"
						if(0.5 to 0.65)
							BrakesDesc = "Well Below Average"
						if(0.65 to 0.85)
							BrakesDesc = "Below Average"
						if(0.85 to 0.95)
							BrakesDesc = "Slightly Below Average"
						if(0.95 to 1.1)
							BrakesDesc = "Average"
						if(1.1 to 1.5)
							BrakesDesc = "Above Average"
						if(1.5 to 2.5)
							BrakesDesc = "Well Above Average"
						if(2.5 to 50)
							BrakesDesc = "Aswome"
					}
					switch(TurningPlace)
					{
						if(0 to 0.25)
							TurningDesc = "Really Awful"
						if(0.25 to 0.5)
							TurningDesc = "Awful"
						if(0.5 to 0.65)
							TurningDesc = "Well Below Average"
						if(0.65 to 0.85)
							TurningDesc = "Below Average"
						if(0.85 to 0.95)
							TurningDesc = "Slightly Below Average"
						if(0.95 to 1.1)
							TurningDesc = "Average"
						if(1.1 to 1.5)
							TurningDesc = "Above Average"
						if(1.5 to 2.5)
							TurningDesc = "Well Above Average"
						if(2.5 to 50)
							TurningDesc = "Aswome"
					}
					switch(FuelPlace)
					{
						if(0 to 0.25)
							FuelDesc = "Really Awful"
						if(0.25 to 0.5)
							FuelDesc = "Awful"
						if(0.5 to 0.65)
							FuelDesc = "Well Below Average"
						if(0.65 to 0.85)
							FuelDesc = "Below Average"
						if(0.85 to 0.95)
							FuelDesc = "Slightly Below Average"
						if(0.95 to 1.1)
							FuelDesc = "Average"
						if(1.1 to 1.5)
							FuelDesc = "Above Average"
						if(1.5 to 2.5)
							FuelDesc = "Well Above Average"
						if(2.5 to 50)
							FuelDesc = "Aswome"
					}

					stat("Max Speed(Standard/Turbo): [round(Car.maxvelocity)]/[round(Car.maxvelocity * Car.turboboost)]mph ([SpeedDesc])")
					stat("Acceleration(Standard/Turbo): 0mph to 100mph in [round(100/Car.acceleration/10,0.1)]/[round(100/Car.acceleration/10/Car.turboboost,0.1)] seconds ([AccelDesc])")
					stat("Brakes: 100mph to 0mph in [round(100/Car.brakes/10,0.1)] seconds ([BrakesDesc])")
					stat("Turning: [Car.turning * 10] degrees per second ([TurningDesc])")
					stat("Fuel(Maintain/Accel/Turbo): [round(Car.maxfuel / 600 / 0.25,0.1)]/[round(Car.maxfuel / 600,0.1)]/[round(Car.maxfuel / 600 / Car.turbofuel,0.1)] minutes ([FuelDesc])")
				stat(RandCar)
			statpanel("Creating Game")
			stat("Number of players currently in", length(players))
			if(maploaded)
				if(!setup  && !setupdone)
					if(!istype(src,/mob/Create/Host))
						stat("--------------------------")
						stat(join)
						stat("--------------------------")
				stat("Number of player slots availible on map",length(Start))
				stat("Number of players going in the next race", length(waiting))
				if(IsReadyToStart())
					stat("Everyone done selecting car?","Yes")
				else
					stat("Everyone done selecting car?","No")
				stat("Map loaded",mapname)
				stat("Map Description", mapdesc)
				stat("Number of laps",maxlaps)
				if(setupdone)
					stat("Selected Car", PC)

			statpanel("People in")
			for(C in players)
				if(C.mob:PC)
					stat(C.mob:PC)
				else
					stat(C.mob)
				stat("Ranking",round(C.ranking))
				stat("Wins",C.wins)
				stat("Races",C.races)
				stat("Times given up",C.giveup)
				stat("Win Percent", C.winpercent)

				//stat(C.mob)
				/*
				if(C.mob in waiting)
					if(C.mob:PC)
						stat(C.mob:PC)
					else
						stat("[C.key]: Not Ready")
				else
					stat("[C.key]: Not in race")
				*/
			if(maploaded)
				statpanel("Track Records")
				for(R in TS.TotalTimes)
					R.Output()

			return ..()

		}

		verb
		{
			Help()
			{
				usr << browse('help.txt')
			}

			Join()
			{
				set hidden = 1
				if(maploaded)
					if(setup)
						return
					if(length(waiting) < length(Start))
						waiting += src
						if(mapname && length(waiting) < length(Start))
							world.status = "Players([length(waiting)]/[length(Start)])"
						else
							world.status = "Already Full"
						world << "\green \b[src]\b joined the game.\green"
						verbs.Remove(/mob/Create/verb/Join)
						Setup()
					else
						src << "\blue The track is full wait for next game.\blue"
			}
		}

		proc
		{
			CarSelected(mob/Car/SC)
			{
				var/mob/Car/TC
				if(!carselected)
					carselected = 1
					LoadGraphics(SC.filename)
					world << "\blue \b[src]\b selected the \b\icon[SC][SC] \b. \blue"
					PC = SC
					PC.name = name
					PC:sclient = client
					for(TC in CarSelect)
						if(TC != PC)
							del(TC)

					PC.suffix = "Ready"
					playermobs -= src
					playermobs += PC
					setup = 0
					setupdone = 1
				carselected = 0

			}

			Setup()
			{
				usr << "\blue Click on a car in the stat panel to select your car for the next race. \blue"
				CarSelect = CarList //new /list()
				/*
				CarSelect += new /mob/Car(null,1,"Car A - All around good car",1)
				CarSelect += new /mob/Car(null,1,"Car B - Good for Begginers",2, 8,70)
				CarSelect += new /mob/Car(null,1,"Car C - Good for Experts",3, 4,150,5,8)
				CarSelect += new /mob/Car(null,1,"Car D - Good for those insane",4, 1,500,3,0)*/
				setup = 1
				suffix = "Not Ready"

/*				switch(input("What car would you like to use?","Car Selection","Car A") in list("Car A", "Car B","Car C","Car D"))
					if("Car A");
					if("Car B")
						PC.acceleration = 9
						PC.maxvelocity = 80
					if("Car C")
						PC.acceleration = 4
						PC.maxvelocity = 150
						PC.brakes = 8
						PC.turning = 8
					if("Car D")
						PC.acceleration = 1
						PC.maxvelocity = 500
						PC.turning = 2
						PC.brakes = 0
				PC.name = name*/

			}
		}

		Join
		{
			New(loc)
			{
				JoinInit()
				return ..(loc)
			}

			Login()
			{
				..()
				if(maploaded && !IsFull())
					src << "\blue A map has been selected and the game hasn't started yet.  If you want to join click on join the game in the stat panel."
				if(maploaded && IsFull())
					src << "\blue The next race is currently full, but you can stay around and watch the race if you want."
				if(!maploaded)
					src << "\blue The host has not selected a map yet.  Once the host has selected a map then you will have the option to join the next race."
				src << "\blue For information on controls type in Help."
			}

			proc
			{
				JoinInit()
				{
				}
			}
		}
	}
}