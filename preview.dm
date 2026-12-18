var
{
	PIcons[]
}

obj
{
	PrevIcon
	{
		icon = 'previcons.dmi'
		icon_state = "unknown"
		layer = FLY_LAYER + 2

		New(x,y)
		{
/*			if(!PIcons)
				PIcons = new /list()

			PIcons += src*/
			loc = locate((x/4)+1,(y/4),1)
			pixel_x = (x % 4)*8
			pixel_y = (y % 4)*8

			return ..(loc)
		}

		Del()
		{
			PIcons -= src
			return ..()
		}

		proc
		{
			DecideIconState(t)
			{

				var/st
				if(t)
					switch(t)
						if(/turf/grass)
							st = "Grass"
						if(/turf/water)
							st = "Water"
						if(/turf/track)
							st = "Track"
						if(/turf/track/wall)
							st = "Wall"
						if(/turf/track/checkpoint)
							st = "Checkpoint"
						if(/turf/track/start)
							st = "Start"
						if(/turf/track/finish)
							st = "Start"
						else
							st = "Unknown"
				else
					st = ""
				icon_state = st
			}
		}
	}
}

proc
{

	GeneratePreview()
	{
		var/i
		var/j
		var/i2
		var/j2
		var/obj/PrevIcon/PI

		var/cx
		var/cy
		var/sx = (world.view * 2 + 1) * 4
		var/sy = (world.view * 2 + 1) * 4

		var/list/L
		var/turf/T
		var/k
		var/p
		var/MainTurfType
		var/Count

		cx = (world.maxx + 1)/ sx
		cy = (world.maxy + 1) / sy


		for(i = 0; i < sx; i++)
			for(j = 0; j <= sy ; j++)
				L = new /list()
				if(cx)
					for(i2 = 1; i2 <= cx; i2++)
						if(cy > 1)
							for(j2 = 1; j2 <= cy; j2++)
								T = locate(i * cx + i2, j * cy + j2,2)
								if(T)
									k = L[T.type]
									k += T.prevweight
									L[T.type] = k
						else
							j2 = 1
							T = locate(i * cx + i2, j * cy + j2,2)
							if(T)
								k = L[T.type]
								k += T.prevweight
								L[T.type] = k
				else
					cx = 1
					if(cy > 1)
						for(j2 = 1; j2 <= cy; j2++)
							T = locate(i * cx + i2, j * cy + j2,2)
							if(T)
								k = L[T.type]
								k += T.prevweight
								L[T.type] = k
					else
						j2 = 1
						T = locate(i * cx + i2, j * cy + j2,2)
						if(T)
							k = L[T.type]
							k += T.prevweight
							L[T.type] = k


				MainTurfType = 0
				Count = 0

				for(k = 1; k <= L.len; k++)
					p = L[k]
					if(L[p] > Count)
						MainTurfType = p
						Count = L[p]
				PI = PIcons[j * sx + i + 1]
				PI.DecideIconState(MainTurfType)

	}
}