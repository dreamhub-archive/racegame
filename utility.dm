var
{
	SinTab[]
	CosTab[]
}

proc
{
/*
	InitTrigTables()
	{
		var/i

		SinTab = new /list()
		CosTab = new /list()

		for(i = 1; i < TRIG_PRECISION + 1; i++)
			SinTab.Add(sin(i - 1))
			CosTab.Add(cos(i - 1))
	}

	Sin(n)
	{
		return SinTab[round((n-1)*(360/TRIG_PRECISION))]
	}

	Cos(n)
	{
		return CosTab[round((n-1)*(360/TRIG_PRECISION))]
	}
*/

	InitTrigTables()
	{
		SinTab = new /list()
		CosTab = new /list()
	}

	CalcScore(mob/Car/C , mob/Car/C2, rankdif)
	{
		var/scorediff
		var/probability
		var/K

		K = 50
		scorediff = C.client.ranking - C2.client.ranking
		probability = 1 / (1 + 10**(-scorediff / 400))
		//world.log << "[C]:[rankdif],[probability]"
		if(rankdif > 0)
			C.client.ranking += K * (1-probability)
			//world.log << "[K] * [(1-probability)]=[K * (1-probability)]"
		else
			C.client.ranking -= K * probability
			//world.log << "[K] * [(1-probability)]=[K * (1-probability)]"
			if(C.client.ranking < 0)
				C.client.ranking = 0

	}

	NoNeg(x)
	{
		if(x > 0)
			return x
		else
			return 0
	}

	Sin(n)
	{
		var/l
		l = SinTab["[n]"]
		if(l == null)
			l = sin(n)
			SinTab["[n]"] = l
		return l
	}

	Cos(n)
	{
		var/l
		l = CosTab["[n]"]
		if(l == null)
			l = cos(n)
			CosTab["[n]"] = l
		return l
	}

	GetTextBar(amount)
	{
		var/Bar
		switch(amount)
			if(0 to 0.1)
				Bar = "----------"
			if(0.1 to 0.2)
				Bar = "*---------"
			if(0.2 to 0.3)
				Bar = "**--------"
			if(0.3 to 0.4)
				Bar = "***-------"
			if(0.4 to 0.5)
				Bar = "****------"
			if(0.5 to 0.6)
				Bar = "*****-----"
			if(0.6 to 0.7)
				Bar = "******----"
			if(0.7 to 0.8)
				Bar = "*******---"
			if(0.8 to 0.9)
				Bar = "********--"
			if(0.9 to 0.999)
				Bar = "*********-"
			if(1)
				Bar = "**********"
		return Bar
	}

	Ticks2Text(t)
	{
		var/hours
		var/minutes
		var/seconds

		if(t == -1)
			return "N/A"

		hours = round(t / 36000)
		t -= hours * 36000
		minutes = round(t / 600)
		t -= minutes * 600
		seconds = round(t / 10)
		t -= seconds * 10

		if(hours > 0)
			return "[hours]:[NumberPad(minutes,2)]:[NumberPad(seconds,2)].[t]"
		else
			return "[minutes]:[NumberPad(seconds,2)].[t]"
	}

	NumberPad(num,digits)
	{
		var/temp = num
		var/count = 0
		var/text = "[num]"

		if(temp == 0)
			count = 1

		while(temp > 0)
			temp = round(temp/10)
			count++

		for(temp = 0; temp < digits - count; temp++)
			text = "0" + text

		return text
	}

	IsReadyToStart()
	{
		var/mob/Create/M
		for(M in waiting)
			if(!M.setupdone && M.client)
				return 0
		return 1
	}

	IsFull()
	{
		return (length(waiting) == length(Start))
	}

	GetDesc(Min, Max, Avg, Value)
	{
		var/UValue = (Value - Min)/(Max - Min)
		var/UAvg = (Avg - Min)/(Max - Min)

		switch(UValue)
			if(0)
				return "Worst"
			if(1)
				return "Best"
			if(0 to UAvg * 0.25)
				return "Well Below Average"
			if(UAvg * 0.25 to UAvg * 0.50)
				return "Below Average"
			if(UAvg * 0.50 to UAvg * 0.75)
				return "Slightly Below Average"
			if(UAvg * 0.75 to UAvg * 1.25)
				return "Average"
			if(UAvg * 1.25 to UAvg * 1.50)
				return "Above Average"
			if(UAvg * 1.50 to UAvg * 1.75)
				return "Well Above Average"
			if(UAvg * 1.75 to 99999999999)
				return "Awsome"
		return "Error!"
	}

}
