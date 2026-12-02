net.Receive( "simfphys_plyrequestinfo", function( length )
	local ent = net.ReadEntity()

	if not simfphys.IsCar( ent ) then return end

	ent.VehicleInfo = {}
	ent.VehicleInfo.torque =  net.ReadFloat()
	ent.VehicleInfo.horsepower = net.ReadFloat()
	ent.VehicleInfo.maxspeed = net.ReadFloat()
	ent.VehicleInfo.weight = net.ReadFloat()
end )
