var
{
	tempmap[]
	start_x
	start_y
}

proc
{
	GenerateRandomMap(roadwidth = 5, tilewidth = 7, xsize = 5, ysize = 5, minlength = 6, maxlength = 50, turnprob = 10, numcheckpoints = 3, zlevel = 1)
	{
		start_x = rand(2,xsize - 1)
		start_y = rand(2,ysize - 1)

		tempmap = new /list(xsize, ysize)

	}
}