extends RefCounted
## Derive body color anchors for an optional subtle continuous head tint.
## These anchors no longer posterize the head: source artwork is the default.
## This changes rendering, never source PNGs, geometry or motion.
static func from_body(image: Image) -> PackedColorArray:
	var samples: Array[Vector3] = []
	for y in range(16,34):
		for x in range(66,315):
			var c := image.get_pixel(x,y)
			if c.a>0.8 and c.g>c.r*1.015 and c.g>c.b*1.10 and c.get_luminance()>0.13:
				samples.append(Vector3(c.r,c.g,c.b))
	samples.sort_custom(func(a: Vector3,b: Vector3) -> bool: return a.dot(Vector3(0.2126,0.7152,0.0722))<b.dot(Vector3(0.2126,0.7152,0.0722)))
	var centers: Array[Vector3] = []
	for i in range(6): centers.append(samples[int(float(samples.size()-1)*(float(i)+0.5)/6.0)])
	for iteration in range(12):
		var sums: Array[Vector3] = []
		var counts: Array[int] = []
		for i in range(6):
			sums.append(Vector3.ZERO)
			counts.append(0)
		for sample: Vector3 in samples:
			var best := 0
			var error := INF
			for i in range(6):
				var d := sample.distance_squared_to(centers[i])
				if d<error:
					error=d
					best=i
			sums[best] += sample
			counts[best] += 1
		for i in range(6):
			if counts[i]>0: centers[i]=sums[i]/float(counts[i])
	centers.sort_custom(func(a: Vector3,b: Vector3) -> bool: return a.dot(Vector3(0.2126,0.7152,0.0722))<b.dot(Vector3(0.2126,0.7152,0.0722)))
	var result := PackedColorArray()
	for center: Vector3 in centers:
		# Use an actual sampled body color nearest the cluster center, not a new tint.
		var representative := samples[0]
		var error := INF
		for sample: Vector3 in samples:
			var d := sample.distance_squared_to(center)
			if d<error:
				error=d
				representative=sample
		result.append(Color(representative.x,representative.y,representative.z,1.0))
	return result
