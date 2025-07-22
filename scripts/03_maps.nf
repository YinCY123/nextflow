def scores = ["bett": 100, "petter": "did not finished", "andrew": 86.231]
println scores.petter
scores["petter"] = 3
scores["Cedric"] = 120

// using + to add elements
def new_scores = scores + ["petter": 3, "Cedric": 120]
println new_scores

// when adding two maps, the first map is copied and then 
// appended with the keys from the second map. Any conflicting 
// keys are overwritten by the second map.

// Copying a map with the + operator is a safer way to modify 
// maps in Nextflow, specifically when passing maps through 
// channels. This way, a new instance of the map will be created,
// and any references to the original map won’t be affected.