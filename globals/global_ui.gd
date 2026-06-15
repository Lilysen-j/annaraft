extends Node
signal showed_menu
signal closed_menu
signal showed_inventory(inventoryData:Array[ItemStorage])
signal closed_inventory
signal updated_inventory(inventory:Array[ItemStorage])
signal updated_hotbar(currentlySelected:int,inventory:Array[ItemStorage] )
