obj
{
	GasBar
	{
		name = ""
		icon = 'gasbar.dmi'
		icon_state = "0"

		proc
		{
			SetImage(number)
			{
				icon_state = "[round((number+1.66667)/3.33)]"
			}
		}
	}
}