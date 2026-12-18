obj
{
	StartIcon
	{
		name = "Start the Game"

		Click()
		{
			usr:Start()
		}
	}

	UnloadIcon
	{
		name = "Unload the current Map"

		Click()
		{
			UnloadMap()
		}
	}

	JoinIcon
	{
		name = "Join the Game"

		Click()
		{
			usr:Join()
			usr.client.statpanel = "Car Select"
		}
	}
	HostIcon
	{
		name = "Host the game for online play"

		Click()
		{
			world.OpenPort()
		}
	}
}
mob
{
	Create
	{

		layer = 0

		New(loc)
		{
			..(loc)

			if(client)
				playermobs += src

			return
		}

		Host
		{
			Stat()
			{
				var
				{
					obj/StartIcon/start = new()
					obj/UnloadIcon/unload = new()
					obj/JoinIcon/join = new()
					obj/HostIcon/host = new()
				}

				if(!maploaded)
					statpanel("Select Map",maps)
				if(maploaded)
					statpanel("Creating Game")
					stat("-------------------------")
					stat(start)
					stat(unload)
					if(!setup  && !setupdone)
						stat(join)
					if(!world.port)
						stat(host)
					stat("-------------------------")

				return ..()
			}
			Login()
			{
				..()
				src << "\blue Click on a map name in the stat panel to load a map or type Help to get playing information. \blue "
				return
			}

			proc
			{
				HostInit()
				{

				}
			}
			verb
			{
				/*
				OutMaps()
				{
					var/list/L
					var/F
					L = GetMaps()
					for(F in L)
						src << F
				}*/

				Boot(client/Player in players)
				{

					Player << "You have been booted."
					del(Player)
				}

				Ban(client/Player in players)
				{
					Player << "You have been banned."
					bannedkeys.Add(Player)
					del(Player)
				}

				SetLaps(amount as num)
				{
					maxlaps = amount
				}

				SetMinRank(amount as num)
				{
					minrank = amount
					if(maxrank < minrank)
						maxrank = minrank
				}

				SetMaxRank(amount as num)
				{
					maxrank = amount
					if(minrank > maxrank)
						minrank = maxrank
				}

				Start()
				{
					set hidden = 1
					var/mob/Create/M
					var/client/C
					if(!length(waiting))
						usr << "\blue You need at least one player to start a race! \blue"
						return
					for(M in waiting)
						if(!M.setupdone && M.client)
							usr << "[M] is still setting up his settings."
							return
					world.status = "Already Started"
					world.mob = /mob/Watcher
					gamestarted = 1
					SmoothTrack()
					for(M in waiting)
						C = M.client
						//C.mob = new /mob/Car/PC()
						if(C)
							C.mob = M.PC
							C.mob:angle = mapangle
							Cars += C.mob
							C.mob:GotoStart()
							C.mob:resetloc = C.mob.loc
							LoadGraphics(C.mob:filename)
							C.mob:SetImage()
							C.mob:fuel = C.mob:maxfuel
							C.mob:health = C.mob:maxhealth
//							C.LD.Show()
//							spawn()
//								C.UpdateTimer()
					for(C in players)
						if(!istype(C.mob,/mob/Car))
							C.mob = new /mob/Watcher()
							C.mob.name = C.key
					countdown = 1
					world << "\b 3\b"
					sleep(10)
					world << "\b 2\b"
					sleep(10)
					world << "\b 1\b"
					sleep(10)
					world << "\b Go!\b"
					ticks = 0
					countdown = 0

				}

				LoadM(fname as file)
				{
					set hidden = 1
					set name = "Load Map"
					LoadMap(fname)
					//CountCheckPoint()
					//world.name = "Racing Game([fn]) Players([length(waiting)]/[length(Start)])"
					world.status = "Players([length(waiting)]/[length(Start)])"
					world << "\b\blue [mapname]\b \blue \blue map has been loaded.  If you want to join in the next race click on join the game in the stat panel. \blue"
				}
			}
		}
	}
}