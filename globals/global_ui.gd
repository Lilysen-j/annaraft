extends Node

@warning_ignore("unused_signal")
signal showed_menu
@warning_ignore("unused_signal")
signal closed_menu
@warning_ignore("unused_signal")
signal showed_inventory(inventoryData:Array[ItemStorage])
@warning_ignore("unused_signal")
signal closed_inventory
@warning_ignore("unused_signal")
signal updated_inventory(inventory:Array[ItemStorage])
@warning_ignore("unused_signal")
signal updated_hotbar(currentlySelected:int,inventory:Array[ItemStorage] )
@warning_ignore("unused_signal")
signal changed_hp(hp:float)
@warning_ignore("unused_signal")
signal ticked()
@warning_ignore("unused_signal")
signal start_dialog(personName:String,dialogName:String)
@warning_ignore("unused_signal")
signal end_dialog()
@warning_ignore("unused_signal")
signal start_crafting()
@warning_ignore("unused_signal")
signal stop_crafting()
