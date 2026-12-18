TrackScores
{
	var
	{
		filename
		TotalTimes[]
		LapTimes[]
	}

	New(sfile)
	{
		TotalTimes = new()
		LapTimes = new()
		filename = sfile
		Load(sfile)
	}

	Del()
	{
		Save(filename)
	}

	proc
	{
		AddTime(total = 1, person, carname, date, time)
		{
			var/Record/R = new()
			R.person = person
			R.carname = carname
			R.date = date
			R.time = time
			if(total)
				TotalTimes += R
				SortTotal()
			else
				LapTimes += R
				SortLap()
		}

		SortTotal()
		{
			var/MaxCount
			var/Record/MaxRecord
			var/Record/R
			var/NOPL[]
			var/T[]
			T = new /list()
			T = TotalTimes.Copy()
			NOPL = new /list()
			while(length(T))
				for(R in T)
					if(R.time < MaxCount)
						MaxCount = R.time
						MaxRecord = R

				NOPL += MaxRecord
				T.Remove(MaxRecord)
				MaxCount = 0

			del(T)
			TotalTimes = NOPL

		}

		SortLap()
		{
			var/MaxCount
			var/Record/MaxRecord
			var/Record/R
			var/NOPL[]
			var/T[]
			T = new /list()
			T = LapTimes.Copy()

			NOPL = new /list()
			while(length(T))
				for(R in T)
					if(R.time < MaxCount)
						MaxCount = R.time
						MaxRecord = R

				NOPL += MaxRecord
				T.Remove(MaxRecord)
				MaxCount = 0

			del(T)
			LapTimes = NOPL
		}

		Save(sname)
		{
			var/Record/L
			var/savefile/S = new(sname)
			S << length(TotalTimes)
			for(L in TotalTimes)
				L.Save(S)
			S << length(LapTimes)
			for(L in LapTimes)
				L.Save(S)
		}

		Load(sname)
		{
			var/savefile/S = new(sname)
			var/Logs
			var/i
			var/Record/L
			S >> Logs
			for(i = 0; i < Logs; i++)
				L = new()
				L.Load(S)
				TotalTimes+=L
			S >> Logs
			for(i = 0; i < Logs; i++)
				L = new()
				L.Load(S)
				LapTimes+=L
		}
	}
}

Record
{
	var
	{
		time
		date
		person
		carname
	}

	proc
	{
		Save(S)
		{
			S << person
			S << carname
			S << date
			S << time
		}

		Load(S)
		{
			S >> person
			S >> carname
			S >> date
			S >> time
		}

		Output()
		{
			stat("[time2text(date)]: [person],[carname] - [Ticks2Text(time)]")
		}
	}
}
