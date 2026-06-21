extends Node

@export var dino_script_path: String = ""  # Path to the .dino file or code (string)

var interpreter: DSInterpreter
var ast: Array

func dino_init():
	if dino_script_path == "":
		return
	
	ast = DinoCompiler.get_ast(dino_script_path)
	interpreter = DSInterpreter.new()
	_register_native_functions()
	pass
	

func dino_run():
	if interpreter!=null:
		interpreter.run(ast)
		if interpreter.existsFunc("Start"):
			call_deferred("_execute_start")
	pass

# This function will execute safely when all nodes have already been created
func _execute_start():
	interpreter.callFunc("Start", [])

func dino_reg_native_func(func_name:String, _func: Callable):
	interpreter.registerNativeFunc(func_name, _func)
	pass


func _register_native_functions():
	interpreter.registerNativeFunc("print", __print)
	interpreter.registerNativeFunc("call_obj", _native_call_obj)
	interpreter.registerNativeFunc("set_obj_var", _native_set_obj_var)
	interpreter.registerNativeFunc("get_obj_var", _native_get_obj_var)
	
		
func __print(arg):
	print(arg)
	pass


#  Call the DinoSource function on this object.
func run_dino_func(func_name: String, args: Array):
	if interpreter == null: return null
	return interpreter.callFunc(func_name, args)

# Change the DinoSource variable on this object
func set_dino_var(var_name: String, value):
	if interpreter == null: return
	interpreter.setGlobalVar(var_name, value)

# Get the value of the DinoSource variable from this object
func get_dino_var(var_name: String):
	if interpreter == null: return null
	return interpreter.getGlobalVar(var_name)
	
# Calling a function on another object
# Syntax in Dino: call_obj("Path/To/Node", "function_name", arg1, arg2...)
func _native_call_obj(...args):
	if args.size() < 2: 
		push_error(" [Dino] call_obj requires at least 2 arguments (path, function_name)")
		return null
	
	var path = args[0]
	var func_name = args[1]
	var func_args = args.slice(2)
	
	var target_node = get_node_or_null(path)
	if target_node == null:
		push_error("[Dino] Node on path '" + path + "' not found!.")
		return null
		
	if not target_node.has_method("run_dino_func"):
		push_error("[Dino] Node '" + path + "' does not have a DinoComponent.gd!")
		return null
		
	if target_node.interpreter == null:
		push_error("[Dino] Node interpreter '" + path + "' has not been initialized yet!")
		return null
		
	return target_node.run_dino_func(func_name, func_args)

# Changing a variable on another object
# Dino: set_obj_var("Path/To/Node", "name_var", value)
func _native_set_obj_var(...args):
	if args.size() < 3: return
	
	var path = args[0]
	var var_name = args[1]
	var value = args[2]
	
	var target_node = get_node(path)
	if target_node and target_node.has_method("set_dino_var"):
		target_node.set_dino_var(var_name, value)
	else:
		push_error("Dino: Unable to modify variable '" + var_name + "' on node '" + path + "'")

#  Reading a variable from another object
# Dino: get_obj_var("Path/To/Node", "name_var")
func _native_get_obj_var(...args):
	if args.size() < 2: return null
	
	var path = args[0]
	var var_name = args[1]
	
	var target_node = get_node(path)
	if target_node and target_node.has_method("get_dino_var"):
		return target_node.get_dino_var(var_name)
	return null
