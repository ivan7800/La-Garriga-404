extends RefCounted

# Keep the four established geometry tiers in life.quality. Extra presets
# refine render scale and range without changing that field for old builds.
const NAMES:=["Ultra Low","Intel UHD","Low","Medium","High","Ultra","Steam Deck","Web ligero","Web equilibrado"]
const TIER:=[0,0,0,1,2,3,1,0,0]
const SCALE:=[0.5,0.6,0.72,0.92,1.0,1.0,0.83,0.6,0.85]
const FAR:=[160,230,285,680,1080,1800,560,195,285]
const LEGACY:=[1,6,4,5]
var delay:=0.0
var slow:=0.0
var fast:=0.0

func reset():
	delay=4
	slow=0
	fast=0

func sample(dt:float,fps:float,current:float,ceiling:float)->float:
	# Two sustained thresholds, asymmetric recovery and a cooldown per step.
	delay=maxf(0,delay-dt)
	if delay>0 or fps<=0:return current
	slow=slow+dt if fps<27 else 0
	fast=fast+dt if fps>36 else 0
	if slow>=3 and current>0.5:
		reset()
		return maxf(0.5,current-0.05)
	if fast>=10 and current<ceiling:
		reset()
		return minf(ceiling,current+0.05)
	return current
