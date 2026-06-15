# Add it to [Project Settings → Autoload]
extends Node

var ast_cache: Dictionary = {}

func get_ast(script_path: String) -> Array:

	if ast_cache.has(script_path):
		return ast_cache[script_path]
	
	var code = FileAccess.get_file_as_string(script_path)
	if code == "":
		push_error("DinoCompiler: File not found: " + script_path)
		return []
	
	var preproc = DSPreprocessor.new()
	var clear_code = preproc.process(code)
	var lexer = DSLexer.new()
	var parser = DSParser.new([])
	var tokens = lexer.LexerRun(clear_code)
	parser.tokens = tokens
	var ast = parser.parse()
	
	ast_cache[script_path] = ast
	return ast

func clear_cache():
	ast_cache.clear()
