obj
{
	LED
	{

		layer = FLY_LAYER

		var
		{
			offset = 0
		}

		icon = 'LEDNum.dmi'

		New(off)
		{
			offset = off
			return ..(null)
		}

	}
}

LEDDisplay
{
	var
	{
		LEDPieces[]
		client/client
		show = 0
		x = 1
		y = 1
	}

	Time
	{
		var
		{
			hr = 0
			min = 0
			sec = 0
			Panel[]

		}

		New(p_client, hour = 0, minute = 2, second = 2, initoffset = 0)
		{
			var/offset = initoffset
			var/obj/LED/L
			var/i
			LEDPieces = new /list()
			Panel = new /list()
			client = p_client
			if(hour > 2)
				hour = 2
			if(minute > 2)
				minute = 2
			if(second > 2)
				second = 2
			hr = hour
			min = minute
			sec = second
			i = 0
			while(i < hour)
			{
				L = new(offset)
				L.layer++
				offset += 12
				i++
				LEDPieces += L
			}

			if(hour > 0  && minute > 0)
			{
				L = new(offset)
				L.layer++
				offset += 12
				LEDPieces += L
			}

			i = 0
			while(i < minute)
			{
				L = new(offset)
				L.layer++
				offset += 12
				i++
				LEDPieces += L
			}

			if(minute > 0 && second > 0)
			{
				L = new(offset)
				L.layer++
				offset += 12
				LEDPieces += L
			}

			i = 0
			while(i < second)
			{
				L = new(offset)
				L.layer++
				offset += 12
				i++
				LEDPieces += L
			}

			for(i = 0; i < length(LEDPieces);i++)
			{
				L = new()
				if(i == 0)
					L.icon_state = "Left Panel"
				if(i == length(LEDPieces) - 1)
					L.icon_state = "Right Panel"
				if(!L.icon_state)
					L.icon_state = "Middle Panel"
				Panel += L
			}
		}

		proc
		{
			Show()
			{
				var/obj/LED/L
				var/i

				if(show)
					return

				for(i = 1; i < length(LEDPieces) + 1; i++)
					L = LEDPieces[i]
					L.screen_loc = "[x + i],[y]"

				for(i = 1; i < length(Panel) + 1; i++)
					L = Panel[i]
					L.screen_loc = "[x + i],[y]"

				client.screen += LEDPieces
				client.screen += Panel
				show = 1

			}

			Hide()
			{
				if(!show)
					return
				client.screen -= LEDPieces
				client.screen -= Panel
				show = 0
			}

			SetTime(time as num)
			{
				var/timeformat
				var/timetext
				var/i
				var/obj/LED/L
				timeformat += Letter("h",hr)
				if(hr > 0 && min > 0)
					timeformat += ":"
				timeformat += Letter("m",min)
				if(min > 0 && sec > 0)
					timeformat += ":"
				timeformat += Letter("s",sec)

				timetext = Ticks2Text(time)
				for(i = 1; i < length(timetext) + 1;i++)
					L = LEDPieces[i]
					L.icon_state = copytext(timetext,i,i+1)

			}
		}
	}
}

proc
{
	Letter(text,length)
	{
		var/i
		var/t = ""
		for(i = 0; i < length; i++)
			t += text

		return t
	}
}