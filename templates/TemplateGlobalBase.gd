# Copyright (c) 2026 Liam Sherwin. All rights reserved.
# This file is part of the Spectrum Lighting Engine, licensed under the GPL v3.0 or later.
# See the LICENSE file for details.

class_name GlobalBaseClass extends Object
## The GlobalBaseClass (GBC) defines the required member variables, signals, constructors, and methods
## that a class must implement to be compatible with the global ComponentClassList and CoreObjectDB.
##
## Any class can extend any built-in Godot class (e.g., Node, RefCounted) as long as it implements
## the following structure and methods.

@warning_ignore_start("unused_signal", "unused_private_class_variable", "unused_parameter")

## Emitted when the user-defined name of this object changes.
signal name_changed(new_name: String)

## Emitted when this object is to be deleted (freed from memory). 
## Required to notify any other scripts referencing this object to de-reference it.
## param from is a refernce to this object
signal delete_requested(from: Object)


## The user-defined name of this object. The variable name can be arbitrary.
var _name: String

## The UUID of this object. The variable name can be arbitrary.
var _uuid: String

## The class name of this object. Must be set by any class that extends this base class.
var _class_name: String

## The inheritance tree of this object. Defaults to include this class.
var _class_tree: Array[String]

## The SettingsManager instance associated with this object. Variable name can be arbitrary.
var _settings: SettingsManager

## Set to store all GlobalBaseClass parents of this object. Variable name can be arbitrary.
var _parent_objects: Set = Set.new(TYPE_OBJECT)

## The ChildType for this object. Variable name can be arbitrary.
var _child_type: ChildManager.ChildType = ChildManager.ChildType.NONE_EXCLUSIVE

## True if delete() had been called. Variable name can be arbitrary.
var _is_deleted_requested: bool = false


## Constructor. Must support defining the object's UUID.
## p_uuid is optional and defaults to a new UUID, useful when using PackedScene.instantiate.
func _init(p_uuid: String = UUID.v4(), ...p_args: Array[Variant]) -> void:
	_uuid = p_uuid
	_set_class_name("GlobalBaseClass")
	
	_settings.set_owner(self)
	_settings.set_inheritance_array(_class_tree)


## Returns the user-defined name of this object.
func get_uname() -> String:
	return _name


## Returns the UUID of this object.
func get_uuid() -> String:
	return _uuid


## Returns the class name of this object.
func get_class_name() -> String:
	return _class_name


## Returns the base class of this object
func get_base_class() -> String:
	return _class_tree[-1]


## Returns a copy of the inheritance tree for this object.
func get_class_tree() -> Array[String]:
	return _class_tree.duplicate()


## Returns the SettingsManager for this object.
func get_settings() -> SettingsManager:
	return _settings


## Returns the first parent object. 
## Mutiple parents can exist if ChildMode is NONE_EXCLUSIVE, see get_parent_objects
func get_parent_object() -> GlobalBaseClass:
	return _parent_objects.get_at(0) if _parent_objects.size() else null


## Returns all parent objects
func get_parent_objects() -> Array:
	return _parent_objects.get_as_array()


## Returns the ChildType of this object
func get_child_type() -> ChildManager.ChildType:
	return _child_type


## Sets the name of this object. If p_no_signal is true, the name_changed signal is not emitted.
func set_uname(p_name: String, p_no_signal: bool = false) -> void:
	_name = p_name
	
	if not p_no_signal:
		name_changed.emit(_name)


## Returns true if delete() has been called and delete_requested has been emitted
func is_delete_requested() -> bool:
	return _is_deleted_requested


## Emits the delete_requested signal to notify that this object should be deleted.
func delete() -> void:
	_is_deleted_requested = true
	delete_requested.emit(self)


## Returns a JSON-compliant dictionary containing a serialized version of this object.
func serialize(p_flags: Data.SerializationFlags) -> Dictionary[String, Variant]:
	return {
		"name": _name,
		"class_name": _class_name,
	}.merged({} if p_flags & Data.SerializationFlags.NO_UUID else {
		"uuid": _uuid,
	})


## Deserializes data either read from disk or returned by serialize().
func deserialize(p_serialized_data: Dictionary, p_flags: Data.SerializationFlags) -> void:
	set_uname(type_convert(p_serialized_data.get("name", _name), TYPE_STRING), true)
	
	if not p_flags & Data.SerializationFlags.NO_UUID:
		_uuid = type_convert(p_serialized_data.get("uuid", _uuid), TYPE_STRING)


## Sets the class name for this object and appends it to the inheritance tree.
## This should be called by each child class during initialization.
func _set_class_name(p_class_name: String) -> void:
	_class_name = p_class_name
	_class_tree.append(p_class_name)


## Sets the ChildType for this object
func _set_child_type(p_child_type: ChildManager.ChildType) -> void:
	_child_type = p_child_type


## Sets the parent object, returns true if it was changed
## Only works when ChildMode == EXCLUSIVE
func _set_parent(p_parent: GlobalBaseClass) -> bool:
	if _child_type != ChildManager.ChildType.EXCLUSIVE:
		push_error("ChildType must be ChildType.EXCLUSIVE to use _set_parent")
		return false
	
	if _parent_objects.size() and is_instance_valid(p_parent):
		push_error("This object already has a parent. Use _set_parent(null) to remove")
		return false
	
	_parent_objects.clear()
	_parent_objects.add(p_parent)
	
	return true


## Adds a parent object, returns true if it was changed
## Only works when ChildMode == NONE_EXCLUSIVE
func _add_parent(p_parent: GlobalBaseClass) -> bool:
	if _child_type != ChildManager.ChildType.NONE_EXCLUSIVE:
		push_error("ChildType must be ChildType.NONE_EXCLUSIVE to use _add_parent")
		return false
	
	_parent_objects.add(p_parent)
	return true


## Removes a parent object, returns true if it was changed
## Only works when ChildMode == NONE_EXCLUSIVE
func _remove_parent(p_parent: GlobalBaseClass) -> bool:
	if _child_type != ChildManager.ChildType.NONE_EXCLUSIVE:
		push_error("ChildType must be ChildType.NONE_EXCLUSIVE to use _remove_parent")
		return false
	
	_parent_objects.remove(p_parent)
	return true
