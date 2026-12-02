local simfphys = simfphys

simfphys.DamageEnabled = false
simfphys.DamageMul = 1
simfphys.pDamageEnabled = false
simfphys.Fuel = true
simfphys.FuelMul = 0.1

simfphys.VERSION = 468
simfphys.VERSION_GITHUB = 0

simfphys.pSwitchKeys = {[KEY_1] = 1,[KEY_2] = 2,[KEY_3] = 3,[KEY_4] = 4,[KEY_5] = 5,[KEY_6] = 6,[KEY_7] = 7,[KEY_8] = 8,[KEY_9] = 9,[KEY_0] = 10}
simfphys.pSwitchKeysInv = {[1] = KEY_1,[2] = KEY_2,[3] = KEY_3,[4] = KEY_4,[5] = KEY_5,[6] = KEY_6,[7] = KEY_7,[8] = KEY_8,[9] = KEY_9,[10] = KEY_0}

FUELTYPE_NONE = 0
FUELTYPE_PETROL = 1
FUELTYPE_DIESEL = 2
FUELTYPE_ELECTRIC = 3

game.AddParticles("particles/vehicle.pcf")
game.AddParticles("particles/fire_01.pcf")

-- Maybe precache on vehicle spawn instead?
PrecacheParticleSystem("fire_large_01")
PrecacheParticleSystem("WheelDust")
PrecacheParticleSystem("smoke_gib_01")
PrecacheParticleSystem("burning_engine_01")

cvars.AddChangeCallback( "sv_simfphys_enabledamage", function( convar, oldValue, newValue ) simfphys.DamageEnabled = ( tonumber( newValue )~=0 ) end)
cvars.AddChangeCallback( "sv_simfphys_damagemultiplicator", function( convar, oldValue, newValue ) simfphys.DamageMul = tonumber( newValue ) end)
cvars.AddChangeCallback( "sv_simfphys_playerdamage", function( convar, oldValue, newValue ) simfphys.pDamageEnabled = ( tonumber( newValue )~=0 ) end)
cvars.AddChangeCallback( "sv_simfphys_fuel", function( convar, oldValue, newValue ) simfphys.Fuel = ( tonumber( newValue )~=0 ) end)
cvars.AddChangeCallback( "sv_simfphys_fuelscale", function( convar, oldValue, newValue ) simfphys.FuelMul = tonumber( newValue ) end)


CreateConVar( "sv_simfphys_devmode", 1, {FCVAR_NONE},"does nothing, this just here for backwards compatibility. Restrict the tools instead." )
CreateConVar( "sv_simfphys_enabledamage", 1, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"1 = enabled, 0 = disabled" )
CreateConVar( "sv_simfphys_gib_lifetime", 30, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"How many seconds before removing the gibs (0 = never remove)" )
CreateConVar( "sv_simfphys_playerdamage", 1, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"should players take damage from collisions in vehicles?" )
CreateConVar( "sv_simfphys_damagemultiplicator", 1, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"vehicle damage multiplicator" )
CreateConVar( "sv_simfphys_fuel", 1, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"enable fuel? 1 = enabled, 0 = disabled" )
CreateConVar( "sv_simfphys_fuelscale", 0.1, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"fuel tank size multiplier. 1 = Realistic fuel tank size (about 2-3 hours of fullthrottle driving, Lol, have fun)" )
CreateConVar( "sv_simfphys_teampassenger", 0, {FCVAR_REPLICATED , FCVAR_ARCHIVE},"allow players of different teams to enter the same vehicle?, 0 = allow everyone, 1 = team only" )

simfphys.DamageEnabled = GetConVar( "sv_simfphys_enabledamage" ):GetBool()
simfphys.DamageMul = GetConVar( "sv_simfphys_damagemultiplicator" ):GetFloat()
simfphys.pDamageEnabled = GetConVar( "sv_simfphys_playerdamage" ):GetBool()
simfphys.Fuel = GetConVar( "sv_simfphys_fuel" ):GetBool()
simfphys.FuelMul = GetConVar( "sv_simfphys_fuelscale" ):GetFloat()

if not simfphys.Fuel then
	local simfphysFuelSents = {
		gmod_sent_vehicle_fphysics_gaspump = true,
		gmod_sent_vehicle_fphysics_gaspump_electric = true,
		gmod_sent_vehicle_fphysics_gaspump_diesel = true,
		weapon_simfillerpistol = true
	}
	hook.Add( "PreRegisterSENT", "simfphys_RemoveFuelSents", function( _, class )
		if simfphysFuelSents[class] then return false end
	end )

	hook.Add( "PreRegisterSWEP", "simfphys_RemoveFuelSents", function( _, class )
		if simfphysFuelSents[class] then return false end
	end )
end

function simfphys.IsCar( ent )
	if not IsValid( ent ) then return false end

	return ent:GetClass() == "gmod_sent_vehicle_fphysics_base"
end

local plyMeta = FindMetaTable( "Player" )
local ply_InVehicle = plyMeta.InVehicle
local ply_GetVehicle = plyMeta.GetVehicle

function plyMeta:IsDrivingSimfphys()
	if not ply_InVehicle( self ) then return false end

	local Pod = ply_GetVehicle( self )
	if not IsValid( Pod ) then return false end

	local Car = self:GetSimfphys()
	if not Car:IsValid() then return false end

	local GetDriverSeat = Car.GetDriverSeat
	if not GetDriverSeat or not isfunction( GetDriverSeat ) then return false end

	return Pod == Car:GetDriverSeat()
end

function plyMeta:GetSimfphys()
	local veh = ply_GetVehicle( self )
	if veh == NULL then
		return NULL, false
	end

	local tab = veh:GetTable()

	if tab.SPHYSchecked == true then

		return tab.SPHYSBaseEnt, true

	elseif tab.SPHYSchecked == nil then

		local Parent = veh:GetParent()

		if not IsValid( Parent ) then
			tab.SPHYSchecked = false
			
			return NULL, false
		end

		if not simfphys.IsCar( Parent ) then 
			tab.SPHYSchecked = false

			return NULL, false
		end

		tab.SPHYSchecked = true
		tab.SPHYSBaseEnt = Parent
		tab.vehiclebase = Parent -- compatibility for old addons

		return Parent, true
	else

		return NULL, false
	end
end


local function PlayerPickup( ply, ent )
	if ent:GetClass():lower() == "gmod_sent_vehicle_fphysics_wheel" then
		return false
	end
end
hook.Add( "GravGunPickupAllowed", "disableWheelPickup", PlayerPickup )
