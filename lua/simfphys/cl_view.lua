local function GetViewOverride( ent )
	if not ent.customview then
		local vehiclelist = list.Get( "simfphys_vehicles" )[ent:GetSpawn_List()]

		if vehiclelist then
			ent.customview = vehiclelist.Members.FirstPersonViewPos or Vector( 0, -9, 5 )
		else
			ent.customview = Vector( 0, -9, 5 )
		end
	end

	return ent.customview
end

local VIEW_OFFSET = 4
local viewTrace = {}
local ray = {
	mask = 16395, -- MASK_SOLID_BRUSHONLY
	output = viewTrace
}

local lastHitNormal = Vector()

hook.Add( "CalcVehicleView", "simfphysViewOverride", function( Vehicle, ply, view )
	local vehicleBase, valid = ply:GetSimfphys()
	if not valid then return end

	local IsDriverSeat = ply:IsDrivingSimfphys()

	if Vehicle.GetThirdPersonMode == nil or ply:GetViewEntity() ~= ply  then
		return
	end

	if not Vehicle:GetThirdPersonMode() then
		local viewoverride = GetViewOverride( vehicleBase )

		local X = viewoverride.X
		local Y = viewoverride.Y
		local Z = viewoverride.Z

		view.origin = IsDriverSeat and view.origin + Vehicle:GetForward() * X + Vehicle:GetRight() * Y + Vehicle:GetUp() * Z or view.origin + Vehicle:GetUp() * 5

		return view
	end

	local min, max = vehicleBase:GetRenderBounds()
	min:Sub( max )

	local radius = min:Length()
	radius = radius + radius * Vehicle:GetCameraDistance()

	ray.start = view.origin
	ray.endpos = view.origin + view.angles:Forward() * -radius
	util.TraceLine( ray )

	lastHitNormal = viewTrace.Hit and viewTrace.HitNormal or lastHitNormal
	view.origin = viewTrace.HitPos + lastHitNormal * VIEW_OFFSET

	view.drawviewer = true

	return view
end )
