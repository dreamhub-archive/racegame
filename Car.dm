obj
{
	ForceEndIcon
	{
		name = "Force the Game to End"

		Click()
		{
			var/mob/Car/C
			var/numCarsFinished
			var/numMinutesPlayed
			for(C in Cars)
				if(C.won)
					numCarsFinished++
			numMinutesPlayed = ticks

			if(numCarsFinished < 1)
				usr << "Atleast one car must have won the race to force an end game."
				return
			if(numMinutesPlayed < 2)
				usr << "The game must have been played for 2 minutes to force an end game."
				return

			SortCar()
			OutputRanks()
			world.Reset()
		}
	}
}

mob
{
	Car
	{
		RandCar
		{
			name = "Random Car"
			icon = 'Nocar.dmi'

			Click(Location)
			{
				usr:CarSelected(pick(usr:CarSelect))
			}
		}

		var
		{
			client/sclient
		}
		PC
		{
		}

		Click(Location)
		{
			if(Location == "Car Select"  && istype(usr,/mob/Create))
				//usr << "\icon[src][src] was selected."
				usr:CarSelected(src)
		}
		Bump(who)
		{
			velocity /= 2
			return ..(who)
		}

		verb
		{
			Giveup()
			{
				if(!won)
					won = 1
					if(client  && length(players) > 1)
						client.giveup++
					world << "\red [src] gave up. \red"
					if(client)
						client.finishtime = -1
					if(CheckForEnd())
						OutputRanks()
						world.Reset()
					verbs.Remove(/mob/Car/verb/Giveup)
			}

			Reset()
			{
				velocity = 0
				if(resetloc)
					loc = resetloc
					angle = resetangle
					SetImage()
			}
		}
		icon = 'car.dmi'

		New(loc = null,nocreat = 0, nm = "Car", ic = 1, spd = 5, mvel = 100, turn = 6, brk = 20)
		{
			name = nm
			acceleration = spd
			maxvelocity = mvel
			turning = turn
			brakes = brk
			CarIconNum = ic
			GB = new()
			GB.SetImage(100)
			LapTimes = new /list()

			src.Move(loc)
			SetImage()
			//suffix = "Laps: [lap], Checkpoint: [checkpoint]"
			return ..(loc)
		}

		Del()
		{
			Cars -= src
			return ..()
		}

		Logout()
		{
			Giveup()
			del(src)
		}

		Stat()
		{
			var/i
			var/obj/ForceEndIcon/end = new()

			statpanel("Game Stuff")
			stat("Leader",Cars[1])
			stat("Progress", "Rank: [rrank]  Laps: [lap]/[maxlaps]  Checkpoints: [checkpoint]/[maxcheck+1]")
			//stat("Fuel","[GetTextBar(fuel/maxfuel)]")
			stat("Fuel",GB)
			//stat("Damage","[GetTextBar(health/maxhealth)]")
			stat("Speed","[velocity]mph")
			stat("Odometer","[round(distancetraveled/UNIT_PER_MILE,0.1)]miles")
			if(!countdown)
				stat("Race Time", Ticks2Text(ticks))
			for(i = 1; i < length(LapTimes) + 1;i++)
				stat("Lap [i]: [Ticks2Text(LapTimes[i])]")
			statpanel("Ranking",Cars)
			statpanel("Observers",watchers)
			if(client.host  &&  src == usr)
				statpanel("Host")
				stat(end)

#ifdef DEBUG
			statpanel("Debug")
			stat("dx",dx)
			stat("dy",dy)
//			stat("vx",vx)
//			stat("vy",vy)
//			stat("vangle",vangle)
//			stat("ax",ax)
//			stat("ay",ay)
			stat("velocity",velocity)
			stat("angle",angle)
			stat("Reset loc",resetloc)
#endif

			return ..()
		}

		var
		{
			carname
			obj/GasBar/GB
			rrank = 1
			dx = 0
			dy = 0
			angle = 270
			checkpoint = 0
			challengerating = 0
			lap = 0
//			vangle
//			ax
//			ay
//			vx = 0
//			vy = 0
			turbo = 0
			velocity = 0
			turning = 6
			maxvelocity = 100
			acceleration = 5
			accelerating = 0
			brakes = 15
			maxfuel = 2000
			offroad = 0
			fuel
			health
			maxhealth = 100
			weight = 10
			armour = 10
			turboboost = 1.25
			turbofuel = 2
			rank = 1
			carclass = "Standard"
			won = 0
			turf/resetloc
			resetangle
			CarIconNum = 2
			filename
			distancetraveled = 0
			LapTimes[]
		}

		proc
		{
			GotoStart()
			{
//				var/turf/T
//				var/atom/O
				while(!Move(pick(Start)));
/*
					for(O in T)
						if(O.density)
							break
					if(!O)
						loc = T
						break*/
			}

			Save(fname as text)
			{
				fdel(fname)
				var/savefile/s = new /savefile(fname)
				s << name
				s << desc
				s << icon
				s << maxvelocity
				s << acceleration
				s << brakes
				s << turning
				s << maxfuel
				s << maxhealth
				s << weight
				s << armour
				s << turboboost
				s << turbofuel
				s << carclass
				s << rank
				s << offroad

			}

			Load(fname as text)
			{
				var/savefile/s = new /savefile(fname)
				s >> name
				carname = name
				s >> desc
				s >> icon
				s >> maxvelocity
				if(!maxvelocity)
					maxvelocity = initial(maxvelocity)
				s >> acceleration
				if(!acceleration)
					acceleration = initial(acceleration)
				s >> brakes
				if(!brakes)
					brakes = initial(brakes)
				s >> turning
				if(!turning)
					turning = initial(turning)
				s >> maxfuel
				if(!maxfuel)
					maxfuel = initial(maxfuel)
				s >> maxhealth
				if(!maxhealth)
					maxhealth = initial(maxhealth)
				s >> weight
				if(!weight)
					weight = initial(weight)
				s >> armour
				if(!armour)
					armour = initial(armour)
				s >> turboboost
				if(!turboboost)
					turboboost = initial(turboboost)
				s >> turbofuel
				if(!turbofuel)
					turbofuel = initial(turbofuel)
				s >> carclass
				if(!carclass)
					carclass = initial(carclass)
				s >> rank
				if(!rank)
					rank = initial(rank)
				s >> offroad
				if(!offroad)
					offroad = initial(offroad)
			}

/*			GetVAngle()
			{
				if(vx == 0 && vy == 0)
					vangle = -1
					return
				if(vx == 0 && vy > 0)
					vangle = 0
					return
				if(vx == 0 && vy < 0)
					vangle = 180
					return
				if(vx > 0 && vy == 0)
					vangle = 90
					return
				if(vx < 0 && vy == 0)
					vangle = 270
					return
				if(vx == 0)
					world << "[vx],[vy]: Huh?"
				vangle = arctan(vy/vx)

				if(vx > 0 && vy > 0)
					vangle = 90 - vangle
				if(vx > 0 && vy < 0)
					vangle += 90
				if(vx < 0 && vy < 0)
					vangle += 180
				if(vx < 0 && vy > 0)
					vangle += 270
			}*/
			IncVelocity(amount)
			{
/*				vx += Sin(angle) * amount
				vy += Cos(angle) * amount
				velocity = sqrt(vx*vx + vy*vy)

				GetVAngle()

				vx = round(vx)
				vy = round(vy)
				velocity = round(velocity)
				vangle = round(vangle)*/
				velocity += amount
			}

			DecVelocity(amount)
			{/*
				if(velocity == 0)
					return

				var
				{
					cx = vx/(abs(vx)+abs(vy)) * amount
					cy = vy/(abs(vx)+abs(vy)) * amount
				}

				vx -= cx
				//world.log << "[vx]:[cx]"
				vy -= cy
				//world.log << "[vy]:[cy]"
				velocity = sqrt(vx*vx + vy*vy)
				GetVAngle()
				vx = round(vx)
				vy = round(vy)
				velocity = round(velocity)
				vangle = round(vangle)*/
				velocity -= amount
			}

			SetVelocity(amount)
			{/*
				vx = Sin(angle) * amount
				vy = Cos(angle) * amount
				velocity = sqrt(vx*vx + vy*vy)
				GetVAngle()
				vx = round(vx)
				vy = round(vy)
				velocity = round(velocity)
				vangle = round(vangle)*/
				velocity = amount
			}
			Accelerate(p_turbo = 0)
			{
				accelerating = 1
				turbo = p_turbo
			}

			Brake()
			{
				DecVelocity(brakes)

				if(velocity < 0)
					SetVelocity(0)
			}

			Turn(left = 0)
			{
				if(left)
					angle -= turning
				else
					angle += turning

				if(angle >= 360)
					angle -= 360
				if(angle <= 0)
					angle += 360

				if(left)
					if(angle + turning < 90 && angle > 90)
						angle = 90
				else
					if(angle - turning < 90 && angle > 90)
						angle = 90

				if(left)
					if(angle + turning < 180 && angle > 180)
						angle = 180
				else
					if(angle - turning < 180 && angle > 180)
						angle = 180

				if(left)
					if(angle + turning < 270 && angle > 270)
						angle = 270
				else
					if(angle - turning < 270 && angle > 270)
						angle = 270

				if(left)
					if(angle + turning < 360 && angle > 360)
						angle = 0
				else
					if(angle - turning < 360 && angle > 360)
						angle = 0

				if(left)
					if(angle + turning < 0 && angle > 0)
						angle = 0
				else
					if(angle - turning < 0 && angle > 0)
						angle = 0
/*
				ax = Sin(angle)
				ay = Cos(angle)
*/
				SetImage()
			}

			MoveS(nx = 0,ny = 0)
			{
				var
				{
					cx = 0
					cy = 0
					turf/T
				}


				distancetraveled += velocity
				dx += nx
				dy += ny

				while(dx > 100)
					dx -= 200
					cx++
				while(dx < -100)
					dx += 200
					cx--
				while(dy > 100)
					dy -= 200
					cy++
				while(dy < -100)
					dy += 200
					cy--
				while(abs(cx) > 0 || abs(cy) > 0)
				{
					var/i
					var/j

					if(cx > 0)
						i++
						cx--
					if(cx < 0)
						i--
						cx++
					if(cy > 0)
						j++
						cy--
					if(cy < 0)
						j--
						cy++

					T = locate(x+i,y+j,z)

					if(T)
						Move(T)
				}

				pixel_x = (dx*16/100)
				pixel_y = (dy*16/100)

			}

			SetImage()
			{
				var/i = (angle/360*NUM_IMAGES)+1
				var/L[]
				while(i > NUM_IMAGES)
					i -= NUM_IMAGES
				while(i < 1)
					i += NUM_IMAGES

				L = CarIcon[filename]
				if(length(L))
					icon = L[i]
			}
		}
	}
}

CarStats
{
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
}