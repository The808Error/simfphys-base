local lockedPitch = 5
if CLIENT then
	cvars.AddChangeCallback( "cl_simfphys_ms_lockedpitch", function( _, _, val )
		lockedPitch = tonumber( val )
	end )

	lockedPitch = GetConVar( "cl_simfphys_ms_lockedpitch" ):GetFloat()
end

hook.Add( "StartCommand", "simfphys_lockview", function( ply, cmd )
	if ply:GetInfoNum( "cl_simfphys_mousesteer", 0 ) == 0 then return end
	if not ply:IsDrivingSimfphys() then return end

	local vehicle = ply:GetVehicle()
	local ang = cmd:GetViewAngles()

	if ply.Freelook then
		vehicle.lockedpitch = ang.p
		vehicle.lockedyaw = ang.y
		
		return
	end

	vehicle.lockedpitch = vehicle.lockedpitch or 0
	vehicle.lockedyaw = vehicle.lockedyaw or 90

	local dir = 0
	if vehicle.lockedyaw < 90 and vehicle.lockedyaw > -90 then
		dir = math.abs( vehicle.lockedyaw - 90 )
	end
	if vehicle.lockedyaw >= 90 then
		dir = -math.abs( vehicle.lockedyaw - 90 )
	end
	if vehicle.lockedyaw < -90 and vehicle.lockedyaw >= -270 then
		dir = -math.abs( vehicle.lockedyaw + 270 )
	end

	vehicle.lockedyaw = vehicle.lockedyaw + dir * 0.05
	vehicle.lockedpitch = vehicle.lockedpitch + ( lockedPitch - vehicle.lockedpitch ) * 0.05

	if ply:GetInfoNum( "cl_simfphys_ms_lockpitch", 0 ) == 1 then
		ang.p = vehicle.lockedpitch
	end

	ang.y = vehicle.lockedyaw

	cmd:SetViewAngles( ang )
end )
