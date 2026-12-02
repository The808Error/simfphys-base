if SERVER then
	AddCSLuaFile("simfphys/client/fonts.lua")
	AddCSLuaFile("simfphys/client/tab.lua")
	AddCSLuaFile("simfphys/client/hud.lua")
	AddCSLuaFile("simfphys/client/seatcontrols.lua")
	AddCSLuaFile("simfphys/client/lighting.lua")
	AddCSLuaFile("simfphys/client/damage.lua")
	AddCSLuaFile("simfphys/client/poseparameter.lua")
	AddCSLuaFile("simfphys/client/view.lua")
	AddCSLuaFile("simfphys/sound_presets.lua")

	AddCSLuaFile("simfphys/anim.lua")
	AddCSLuaFile("simfphys/base_functions.lua")
	AddCSLuaFile("simfphys/client/request_info.lua")
	AddCSLuaFile("simfphys/base_lights.lua")
	AddCSLuaFile("simfphys/base_vehicles.lua")
	AddCSLuaFile("simfphys/mousesteer_view.lua")

	include("simfphys/base_functions.lua")
	include("simfphys/sound_presets.lua")
	include("simfphys/server/util.lua")
	include("simfphys/server/exitpoints.lua")
	include("simfphys/server/spawner.lua")
	include("simfphys/server/seatcontrols.lua")
	include("simfphys/server/joystick.lua")
	include("simfphys/server/damage.lua")
	include("simfphys/server/poseparameter.lua")

	
	CreateConVar( "sbox_maxsimfphys", 3, { FCVAR_REPLICATED, FCVAR_ARCHIVE } )
	
	duplicator.RegisterEntityClass( "gmod_sent_vehicle_fphysics_base", function( ply, data )
        if ply:CheckLimit( "simfphys" ) then
            return duplicator.GenericDuplicatorFunction( ply, data )
        end
    end, "Data" )
end

if CLIENT then
	killicon.Add( "gmod_sent_vehicle_fphysics_base", "HUD/killicons/simfphys_car", Color( 255, 80, 0, 255 ) )

	include("simfphys/base_functions.lua")
	include("simfphys/sound_presets.lua")
	include("simfphys/client/fonts.lua")
	include("simfphys/client/tab.lua")
	include("simfphys/client/hud.lua")
	include("simfphys/client/seatcontrols.lua")
	include("simfphys/client/lighting.lua")
	include("simfphys/client/damage.lua")
	include("simfphys/client/poseparameter.lua")
	include("simfphys/client/view.lua")
end

include("simfphys/anim.lua")
include("simfphys/base_lights.lua")
include("simfphys/base_vehicles.lua")
include("simfphys/mousesteer_view.lua")


simfphys.ice = CreateConVar( "sv_simfphys_traction_ice", "0.35", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.gmod_ice = CreateConVar( "sv_simfphys_traction_gmod_ice", "0.1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.snow = CreateConVar( "sv_simfphys_traction_snow", "0.7", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.slipperyslime  = CreateConVar( "sv_simfphys_traction_slipperyslime", "0.2", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.grass = CreateConVar( "sv_simfphys_traction_grass", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.sand = CreateConVar( "sv_simfphys_traction_sand", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.dirt = CreateConVar( "sv_simfphys_traction_dirt", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.concrete = CreateConVar( "sv_simfphys_traction_concrete", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.metal = CreateConVar( "sv_simfphys_traction_plyMetal", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.glass = CreateConVar( "sv_simfphys_traction_glass", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.gravel = CreateConVar( "sv_simfphys_traction_gravel", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.rock = CreateConVar( "sv_simfphys_traction_rock", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})
simfphys.wood = CreateConVar( "sv_simfphys_traction_wood", "1", {FCVAR_REPLICATED , FCVAR_ARCHIVE})

function simfphys.UpdateFrictionData()
	simfphys.TractionData = {
		ice = simfphys.ice:GetFloat(),
		gmod_ice = simfphys.gmod_ice:GetFloat(),
		snow = simfphys.snow:GetFloat(),
		slipperyslime = simfphys.slipperyslime:GetFloat(),
		grass = simfphys.grass:GetFloat(),
		sand = simfphys.sand:GetFloat(),
		dirt = simfphys.dirt:GetFloat(),
		concrete = simfphys.concrete:GetFloat(),
		metal = simfphys.metal:GetFloat(),
		glass = simfphys.glass:GetFloat(),
		gravel = simfphys.gravel:GetFloat(),
		rock = simfphys.rock:GetFloat(),
		wood = simfphys.wood:GetFloat()
	}
end

timer.Simple( 0, simfphys.UpdateFrictionData )
