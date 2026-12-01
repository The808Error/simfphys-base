local plyMeta = FindMetaTable( "Player" )
local ply_GetSimfphys = plyMeta.GetSimfphys
local ply_IsDrivingSimfphys = plyMeta.IsDrivingSimfphys

local IsValid = IsValid
local CLIENT = CLIENT
local ACT_HL2MP_SIT = ACT_HL2MP_SIT

hook.Add( "CalcMainActivity", "simfphysSeatActivityOverride", function(ply)
	local veh, inVehicle = ply_GetSimfphys( ply )

	if not inVehicle then return end
	if not IsValid( veh ) then return end

	if ply.m_bWasNoclipping then
		ply.m_bWasNoclipping = nil
		ply:AnimResetGestureSlot( GESTURE_SLOT_CUSTOM )

		if CLIENT then
			ply:SetIK( true )
		end
	end

	ply.CalcIdeal = ACT_HL2MP_SIT
	ply.CalcSeqOverride = veh.GetSeatAnimation and veh:GetSeatAnimation( ply ) or -1

	if not ply_IsDrivingSimfphys( ply ) and ply:GetAllowWeaponsInVehicle() and IsValid( ply:GetActiveWeapon() ) then

		local holdtype = ply:GetActiveWeapon():GetHoldType()

		if holdtype == "smg" then
			holdtype = "smg1"
		end

		local seqid = ply:LookupSequence( "sit_" .. holdtype )

		if seqid ~= -1 then
			ply.CalcSeqOverride = seqid
		end
	end

	return ply.CalcIdeal, ply.CalcSeqOverride
end)


if not CLIENT then return end

local ply_SetPoseParameter = FindMetaTable( "Entity" ).SetPoseParameter
local ply_InvalidateBoneCache = FindMetaTable( "Entity" ).InvalidateBoneCache

hook.Add( "UpdateAnimation", "simfphysPoseparameters", function( ply , vel )
	if not ply_IsDrivingSimfphys( ply ) then return end

	local Car, inVehicle = ply_GetSimfphys( ply )

	if not inVehicle then return end
	if not IsValid( Car ) then return end

	local Steer = Car:GetVehicleSteer()

	ply_SetPoseParameter( ply, "vehicle_steer", Steer )
	ply_InvalidateBoneCache( ply )

	GAMEMODE:GrabEarAnimation( ply )
	GAMEMODE:MouthMoveAnimation( ply )

	return true
end )
