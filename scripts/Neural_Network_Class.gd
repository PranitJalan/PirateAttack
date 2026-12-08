class_name neuralBrain
extends Resource

@export var mutation_chance := 0.1
@export var mutation_strength := 0.3
@export var number_of_layers := 3

@export var layers : Array[int] = []

@export var weights = []
#weights - weights[layer][sending][recieveing]

@export var network : Array[Array]= [[]]
# network - network[layer][node]

func _init(network_layers : Array[int] = [12, 48, 32, 4]):
	layers = network_layers
	number_of_layers = len(network_layers)
	
	# initialize Network
	network.resize(number_of_layers)
	for i in range(number_of_layers):
		network[i] = [] as Array[neuralNode]
		var current_layer
		current_layer = layers[i]
		network[i].resize(current_layer)
		for j in range(current_layer):
			network[i][j] = neuralNode.new()
			network[i][j].bias = 0.1
			network[i][j].value = 0.0
	
	# initilize weights
	weights.resize(number_of_layers-1)
	for i in range(number_of_layers-1):
		var prev_layer
		var next_layer
		prev_layer = layers[i]
		next_layer = layers[i+1]
		weights[i] = []
		weights[i].resize(prev_layer)
		for j in range(prev_layer):
			weights[i][j] = []
			weights[i][j].resize(next_layer)
			for n in range(next_layer):
				weights[i][j][n] = randf_range(-1.0, 1.0)

func compute(input_values : Array[float]) -> Array[float]:
	
	for i in range(layers[0]):
		network[0][i].value = input_values[i]
	
	for n in range(number_of_layers-1):
		for i in range(layers[n+1]):
			var sum = network[n+1][i].bias
			for j in range(layers[n]):
				sum += network[n][j].value * weights[n][j][i]
			network[n+1][i].value = tanh(sum)
	
	var output_values : Array[float]= []
	for i in range(layers[number_of_layers-1]):
		output_values.append(network[number_of_layers-1][i].value)
	return output_values
 
func mutate():
	for i in range(number_of_layers-1):
		for j in range(layers[i]):
			for n in range(layers[i+1]):
				if randf() < mutation_chance:
					weights[i][j][n] += randf_range(-mutation_strength, mutation_strength)
					weights[i][j][n] = clampf(weights[i][j][n], -2.0, 2.0)
	
	for i in range(number_of_layers):
		for j in range(layers[i]):
			if randf() < mutation_chance:
				network[i][j].bias += randf_range(-mutation_strength, mutation_strength)
				network[i][j].bias = clampf(network[i][j].bias, -2.0, 2.0)

func copy() -> neuralBrain:
	var new_brain = neuralBrain.new(layers)
	
	for i in range(number_of_layers-1):
		for j in range(layers[i]):
			for n in range(layers[i+1]):
				new_brain.weights[i][j][n] = weights[i][j][n]
	
	for i in range(number_of_layers):
		for j in range(layers[i]):
			new_brain.network[i][j].bias = network[i][j].bias
			new_brain.network[i][j].value = network[i][j].value
	
	
	return new_brain
