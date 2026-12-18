obj
{
	MapH
	{
		var
		{
			filename
		}

		Click()
		{
			usr:LoadM(filename)
			maploaded = 1
		}
	}

}

proc
{
	UnloadMap()
	{
		var/client/C
		var/obj/PrevIcon/PI
		maploaded = 0
		world.maxz--

		for(C in players)
			C.mob:setupdone = 0
			C.mob:setup = 0
			C.mob.verbs.Add(/mob/Create/verb/Join)
			if(istype(C.mob,/mob/Create/Host))
				C.statpanel = "Select Map"
		world.status = "No Map Loaded"
		for(PI as obj in PIcons)
			PI.DecideIconState()
		del(TS)
	}

	GetMaps(dir = "./maps/")
	{
		var/list/L
		var/list/L2
		var/F
		L = flist(dir)
		L2 = new /list()
		for(F in L)
			if(copytext(F,length(F) - 3) == ".map")
				L2.Add(dir + F)
			if(copytext(F,length(F)) == "/")
				L2 += GetMaps(dir + F)

		return L2
	}

	GetMapHeaders()
	{
		var/list/L
		var/list/L2 = new /list()
		var/F

		L = GetMaps()
		for(F in L)
			L2 += LoadMapHeader(F)

		return L2
	}

	LoadMapHeader(sname)
	{
		var/obj/MapH/M = new()
		var/savefile/S = new(sname)
		var/i
		S >> i
		S >> i
		S >> i
		S >> i
		S >> i
		S >> M.name
		S >> M.desc
		M.suffix = M.desc
		M.filename = sname
		return M

	}

	LoadMap(sname)
	{
		var
		{
			i
			j
			k
			ty
			turf/T
			mz
		}

		maxcheck = 0

		var/savefile/S = new(sname)
		S >> world.maxx
		S >> world.maxy
		S >> mz
		world.maxz += mz
		S >> mapangle
		S >> maxlaps
		S >> mapname
		S >> mapdesc

		for(i = 1; i < world.maxx + 1; i++)
			for(j = 1; j < world.maxy + 1; j++)
				for(k = 2; k < mz + 2; k++)
					S >> ty
					T = new ty(locate(i,j,k))
					T.Load(S)
		TS = new(".\\maprecords\\[mapname].sav")
		GeneratePreview()
	}


	SmoothTrack()
	{
		var/turf/T
		var/turf/T2

		var
		{
			n
			s
			e
			w
		}

		for(T as turf in world)
			if(istype(T,/turf/track/wall))
				n = 0
				s = 0
				e = 0
				w = 0
				T2 = get_step(T,NORTH)
				if(T2)
					if(T2.type == /turf/track)
						n = 1
					if(T2.type == /turf/grass)
						n = 2
				T2 = get_step(T,SOUTH)
				if(T2)
					if(T2.type == /turf/track)
						s = 1
					if(T2.type == /turf/grass)
						s = 2
				T2 = get_step(T,EAST)
				if(T2)
					if(T2.type == /turf/track)
						e = 1
					if(T2.type == /turf/grass)
						e = 2
				T2 = get_step(T,WEST)
				if(T2)
					if(T2.type == /turf/track)
						w = 1
					if(T2.type == /turf/grass)
						w = 2

				if(n == 1 && e == 1)
					T.icon_state = "sww"
				if(n == 1 && w == 1)
					T.icon_state = "sew"
				if(s == 1 && e == 1)
					T.icon_state = "nww"
				if(s == 1 && w == 1)
					T.icon_state = "new"

				if(n == 2 && e == 2  && !s && !w)
					T.icon_state = "swg"
					//world << "[T.x],[T.y],[T.z], [n], [s], [e], [w]"
				if(n == 2 && w == 2 && !s && !e)
					T.icon_state = "seg"
					//world << "[T.x],[T.y],[T.z], [n], [s], [e], [w]"
				if(s == 2 && e == 2 && !n && !w)
					T.icon_state = "nwg"
					//world << "[T.x],[T.y],[T.z], [n], [s], [e], [w]"
				if(s == 2 && w == 2 && !n && !e)
					T.icon_state = "neg"
					//world << "[T.x],[T.y],[T.z], [n], [s], [e], [w]"

			if(istype(T,/turf/track))
				n = 0
				s = 0
				e = 0
				w = 0
				if(istype(get_step(T,NORTH),/turf/track))
					n = 1
				if(istype(get_step(T,SOUTH),/turf/track))
					s = 1
				if(istype(get_step(T,EAST),/turf/track))
					e = 1
				if(istype(get_step(T,WEST),/turf/track))
					w = 1
				if(n && !s && e && !w)
					T.icon_state = "ne"
				if(n && !s && !e && w)
					T.icon_state = "nw"
				if(!n && s && e && !w)
					T.icon_state = "se"
				if(!n && s && !e && w)
					T.icon_state = "sw"
			if(istype(T,/turf/water))
				n = 0
				s = 0
				e = 0
				w = 0
				if(istype(get_step(T,NORTH),/turf/water))
					n = 1
				if(istype(get_step(T,SOUTH),/turf/water))
					s = 1
				if(istype(get_step(T,EAST),/turf/water))
					e = 1
				if(istype(get_step(T,WEST),/turf/water))
					w = 1
				if(n && !s && e && !w)
					T.icon_state = "ne"
				if(n && !s && !e && w)
					T.icon_state = "nw"
				if(!n && s && e && !w)
					T.icon_state = "se"
				if(!n && s && !e && w)
					T.icon_state = "sw"

	}
}

turf
{
	proc
	{
		Save(savefile/S)
		{

		}

		Load(savefile/S)
		{

		}
	}

	var
	{
		friction = 0
		grip = 1
		prevweight = 1
	}

	Enter(mob/M)
	{
		if(istype(M,/mob/Create))
			return 0
		else
			return ..(M)
	}

	grass
	{
		icon = 'grass.dmi'
		friction = 5
		text = ";"

		New(x,y,z)
		{
			icon_state = "[rand(1,10)]"
			return ..(x,y,z)
		}

	}

	water
	{
		text = "~"
		icon = 'water.dmi'
		friction = 16
	}

	track
	{
		text = "."
		icon = 'track.dmi'
		prevweight = 3
		New(x,y,z)
		{
			icon_state = "[rand(0,6)]"
			return ..(x,y,z)
		}

		wall
		{
			text = "#"
			icon = 'wall.dmi'
			density = 1
			prevweight = 4
		}

		start
		{
			text = "|"
			prevweight = 25
			icon = 'finishline.dmi'

			New(turf/x)
			{
				var/retval = ..(x)
				if(x.z > 1)
					if(!Start)
						Start = new /list
					Start.Add(src)
				icon_state = "[rand(0,3)]"
				return retval
			}

			Del()
			{
				Start.Remove(src)
				return ..()
			}

			Entered(mob/Car/Who, oldloc)
			{
				var/i
				if(istype(Who,/mob/Car))
					if(!Who.resetloc)
						Who.resetloc = src
					if(Who.checkpoint == maxcheck)
						Who.resetloc = src
						Who.resetangle = Who.angle
						Who.checkpoint = 0
						Who.lap++
						Who.LapTimes.Add(ticks)
						for(i = Who.lap - 1; i > 0; i--)
							Who.LapTimes[Who.lap] -= Who.LapTimes[i]
					else
						if(Who.checkpoint != 0)
							Who << "\b \red Wrong Checkpoint! \b \red"

					Who.suffix = "Laps: [Who.lap]/[maxlaps], Checkpoint: [Who.checkpoint]/[maxcheck+1]"

					SortCar()

					if(Who.lap == maxlaps  && !Who.won)
						Who.won = 1
						Who.won = 1
						Who.density = 0
						world << "\red[Who] crossed the finish line!"
						Who.client.finishtime = ticks
						if(CheckForEnd())
							SortCar()
							OutputRanks()
							world.Reset()



				if(Who)
					return ..(Who,oldloc)
				else
					return
			}
		}

		finish
		{
			text = "|"
			icon = 'finishline.dmi'
			prevweight = 25

			New(x,y,z)
			{
				var/retval = ..(x,y,z)
				icon_state = "[rand(0,3)]"
				return retval
			}

			Entered(mob/Car/Who, oldloc)
			{
				var/i
				if(istype(Who,/mob/Car))
					if(Who.checkpoint == maxcheck)
						Who.resetloc = src
						Who.resetangle = Who.angle
						Who.checkpoint = 0
						Who.lap++
						Who.LapTimes.Add(ticks)
						for(i = Who.lap; i > 1; i++)
							Who.LapTimes[Who.lap] -= Who.LapTimes[i]

					else
						Who << "\b \red Wrong Checkpoint! \b \red"

					Who.suffix = "Laps: [Who.lap]/[maxlaps], Checkpoint: [Who.checkpoint]/[maxcheck+1]"
					SortCar()
					if(Who.lap == maxlaps  && !Who.won)
						Who.won = 1
						Who.density = 0
						world << "\red[Who] crossed the finish line!"
						Who.client.finishtime = ticks
						TS.AddTime(1,Who.name,Who.carname,world.realtime,ticks)
						if(CheckForEnd())
							SortCar()
							OutputRanks()
							world.Reboot()

				if(Who)
					return ..(Who,oldloc)
				else
					return
			}
		}

		checkpoint
		{
			text = "|"
			prevweight = 25

			Save(savefile/S)
			{
				S << checknum
			}

			Load(savefile/S)
			{
				S >> checknum
				if(checknum > maxcheck)
					maxcheck = checknum
				return ..(loc)

			}

			icon = 'checkpoint.dmi'

			var
			{
				checknum = 1
			}

			Entered(mob/Car/Who, oldloc)
			{
				if(istype(Who,/mob/Car))
					if(Who.checkpoint + 1 == checknum  && !Who.won)
						Who.checkpoint++
						Who.resetloc = src
						Who.resetangle = Who.angle
					else
						if(Who.checkpoint != checknum)
							Who << "\b \red Wrong Checkpoint! \b \red"
					Who.suffix = "Laps: [Who.lap]/[maxlaps], Checkpoint: [Who.checkpoint]/[maxcheck+1]"
					SortCar()

				return ..(Who,oldloc)
			}
		}

		Refuel
		{
			prevweight = 3
			text = ","

			icon = 'refuel.dmi'
			Enter(mob/Car/Who)
			{
				if(!Who.Refueling)
					Who.Refueling = 1
					spawn()
						Who.Refuel()
			}

			Exit(mob/Car/Who)
			{
				Who.Refueling = 0
			}
		}

		yellowline
		{
			text = "."
			icon = 'yellow_lined_road.dmi'

			Save(savefile/S)
			{
				S << icon_state
			}

			Load(savefile/S)
			{
				S >> icon_state
			}
		}

		whiteline
		{
			icon = 'white_lined_road.dmi'
			text = "."

			Save(savefile/S)
			{
				S << icon_state
			}

			Load(savefile/S)
			{
				S >> icon_state
			}
		}
	}
}

mob
{
	Car
	{
		var/Refueling = 0
		proc
		{
			Refuel()
			{
				if(istype(loc,/turf/track/Refuel))
					if(src.velocity == 0)
						src.fuel += 50
						if(src.fuel > src.maxfuel)
							src.fuel = maxfuel
					spawn(5)
						src.Refuel()
			}
		}
	}
}