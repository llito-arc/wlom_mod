local assets =
{
	Asset( "ANIM", "anim/wlom.zip" ),
	Asset( "ANIM", "anim/ghost_wlom_build.zip" ),
}

local skins =
{
	normal_skin = "wlom",
	ghost_skin = "ghost_wlom_build",
}

return CreatePrefabSkin("wlom_none",
{
	base_prefab = "wlom",
	type = "base",
	assets = assets,
	skins = skins, 
	skin_tags = {"WLOM", "CHARACTER", "BASE"},
	build_name_override = "wlom",
	rarity = "Character",
})