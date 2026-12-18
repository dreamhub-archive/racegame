mob
{
	Watcher
	{
		density = 0
		var
		{
			following = 0
			mob/follow
		}

		verb
		{

			Follow(mob/M as mob in Cars)
			{
				if(istype(M,/mob/Car))
					if(following)
						following = 0
						sleep(2)
					client.eye = M
					follow = M
					following = 1
					spawn()
						FPerson(M)
			}
		}

		proc
		{
			FPerson(mob/M)
			{
				if(M)
					if(M.loc)
						src.loc = M.loc
					if(following)
						spawn(1)
							FPerson(M)
				else
					follow = null
			}
		}

		Stat()
		{
			if(follow)
				follow.Stat()
			else
				statpanel("Game Stuff")
				if(!countdown)
					stat("Race Time", Ticks2Text(ticks))
				stat("Leader",Cars[1])
				statpanel("Ranking",Cars)
				statpanel("Observers",watchers)

			return ..()
		}

		New(loc)
		{
			watchers += src
			return ..(loc)
		}

		Del()
		{
			watchers -= src
			return ..()
		}

		Login()
		{
			usr << "\blue The game is already going so you have to wait till next game to play but you still can watch and use the follow command to lock the view on other racers. \blue"
			return ..()
		}
		Logout()
		{
			del(src)
			return ..()
		}
	}
}