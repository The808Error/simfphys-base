util.AddNetworkString( "simfphys_settings" )
util.AddNetworkString( "simfphys_turnsignal" )
util.AddNetworkString( "simfphys_spritedamage" )
util.AddNetworkString( "simfphys_lightsfixall" )
util.AddNetworkString( "simfphys_backfire" )
util.AddNetworkString( "simfphys_plyrequestinfo" )

net.Receive( "simfphys_plyrequestinfo", function( _, ply )
    ply.simeditor_nextrequest = isnumber( ply.simeditor_nextrequest ) and ply.simeditor_nextrequest or 0

    if ply.simeditor_nextrequest > CurTime() then return end

    ply.simeditor_nextrequest = CurTime() + 0.5

    local ent = ply:GetEyeTrace().Entity

    if not simfphys.IsCar( ent ) then return end

    local ent = net.ReadEntity()

    local data = simfphys.BuildVehicleInfo( ent )

    if not data then return end

    net.Start( "simfphys_plyrequestinfo" )
        net.WriteEntity( ent )
        net.WriteFloat( data.torque )
        net.WriteFloat( data.horsepower )
        net.WriteFloat( data.maxspeed )
        net.WriteFloat( data.weight )
    net.Send( ply )
end )

net.Receive( "simfphys_turnsignal", function( _, ply )
    if not ply:IsDrivingSimfphys() then return end

    ply.simturnsignal_nextrequest = ply.simturnsignal_nextrequest or 0
    if ply.simturnsignal_nextrequest > CurTime() then return end
    ply.simturnsignal_nextrequest = CurTime() + 0.5

    local ent = net.ReadEntity()
    local mode = net.ReadInt( 3 )

    if not IsValid( ent ) or ply:GetSimfphys() ~= ent then return end
    ent:SetTSInternal( mode )

    net.Start( "simfphys_turnsignal" )
        net.WriteEntity( ent )
        net.WriteInt( mode, 3 )
    net.Broadcast()
end )

net.Receive( "simfphys_settings", function( length, ply )
    if not ply:IsSuperAdmin() then return end

    local dmgEnabled = net.ReadBool() and 1 or 0
    local giblifetime = net.ReadFloat()

    local dmgMul = net.ReadFloat()
    local pdmgEnabled = net.ReadBool() and 1 or 0

    local fuel = net.ReadBool() and 1 or 0
    local fuelscale = net.ReadFloat()

    local newtraction = net.ReadTable()

    local teamonly = net.ReadBool() and 1 or 0

    RunConsoleCommand("sv_simfphys_enabledamage", dmgEnabled )
    RunConsoleCommand("sv_simfphys_gib_lifetime", giblifetime )
    RunConsoleCommand("sv_simfphys_damagemultiplicator", dmgMul )
    RunConsoleCommand("sv_simfphys_playerdamage", pdmgEnabled )
    RunConsoleCommand("sv_simfphys_fuel", fuel )
    RunConsoleCommand("sv_simfphys_fuelscale", fuelscale )

    RunConsoleCommand("sv_simfphys_teampassenger", teamonly )

    for k, v in pairs( newtraction ) do
        RunConsoleCommand("sv_simfphys_traction_" .. k, v)
    end
    simfphys.UpdateFrictionData()
end)

function simfphys.BuildVehicleInfo( ent )
    if not simfphys.IsCar( ent ) then return false end

    local WheelRad = ent.RearWheelRadius

    if ent.FrontWheelPowered and ent.RearWheelRadius then
        WheelRad = math.max( ent.FrontWheelRadius, ent.RearWheelRadius )
    elseif ent.FrontWheelPowered then
        WheelRad = ent.FrontWheelRadius
    end

    local Mass = 0
    for _, Entity in pairs( constraint.GetAllConstrainedEntities( ent ) ) do
        local EPOBJ = Entity:GetPhysicsObject()
        if IsValid( EPOBJ ) then
            Mass = Mass + EPOBJ:GetMass()
        end
    end

    local data = {}
    data.torque = ent:GetMaxTorque() * (WheelRad / 10) * ent:GetEfficiency() * (1 + (ent:GetTurboCharged() and 0.3 or 0) + (ent:GetSuperCharged() and 0.48 or 0))
    data.horsepower = (data.torque * ent:GetLimitRPM() / 9548.8) * 1.34
    data.maxspeed = ((ent:GetLimitRPM() * ent.Gears[ table.Count( ent.Gears ) ] * ent:GetDifferentialGear()) * 3.14 * WheelRad * 2) / 52
    data.weight = Mass

    return data
end

function simfphys.SpawnVehicle( Player, Pos, Ang, Model, Class, VName, VTable, bNoOwner )
    if not IsValid( Player ) then return end
    if not Player:CheckLimit( "simfphys" )  then return end

    if not bNoOwner then
        if not gamemode.Call( "PlayerSpawnVehicle", Player, Model, VName, VTable ) then return end
    end

    if not util.IsValidModel( Model ) then
        Player:PrintMessage( HUD_PRINTTALK, "ERROR: \""..Model.."\" does not exist! (Class: "..VName..")")
        return
    end

    local Ent = ents.Create( "gmod_sent_vehicle_fphysics_base" )
    if not Ent then return NULL end

    Player:AddCount( "simfphys", Ent )

    Ent:SetModel( Model )
    Ent:SetAngles( Ang )
    Ent:SetPos( Pos )

    Ent:Spawn()
    Ent:Activate()

    Ent.VehicleName = VName
    Ent.VehicleTable = VTable
    Ent.EntityOwner = Player
    Ent:SetSpawn_List( VName )

    if VTable.Members then
        table.Merge( Ent, VTable.Members )

        if Ent.ModelInfo then
            if Ent.ModelInfo.Bodygroups then
                for i = 1, #Ent.ModelInfo.Bodygroups do
                    Ent:SetBodygroup(i, Ent.ModelInfo.Bodygroups[i] )
                end
            end

            if Ent.ModelInfo.Skin then
                Ent:SetSkin( Ent.ModelInfo.Skin )
            end

            if Ent.ModelInfo.Color then
                Ent:SetColor( Ent.ModelInfo.Color )

                local Color = Ent.ModelInfo.Color
                local dot = Color.r * Color.g * Color.b * Color.a
                Ent.OldColor = dot

                local data = {
                    Color = Color,
                    RenderMode = 0,
                    RenderFX = 0
                }
                duplicator.StoreEntityModifier( Ent, "colour", data )
            end
        end

        Ent:SetTireSmokeColor(Vector(180,180,180) / 255)

        Ent.Turbocharged = Ent.Turbocharged or false
        Ent.Supercharged = Ent.Supercharged or false

        Ent:SetEngineSoundPreset( Ent.EngineSoundPreset )
        Ent:SetMaxTorque( Ent.PeakTorque )

        Ent:SetDifferentialGear( Ent.DifferentialGear )

        Ent:SetSteerSpeed( Ent.TurnSpeed )
        Ent:SetFastSteerConeFadeSpeed( Ent.SteeringFadeFastSpeed )
        Ent:SetFastSteerAngle( Ent.FastSteeringAngle )

        Ent:SetEfficiency( Ent.Efficiency )
        Ent:SetMaxTraction( Ent.MaxGrip )
        Ent:SetTractionBias( Ent.GripOffset / Ent.MaxGrip )
        Ent:SetPowerDistribution( Ent.PowerBias )

        Ent:SetBackFire( Ent.Backfire or false )
        Ent:SetDoNotStall( Ent.DoNotStall or false )

        Ent:SetIdleRPM( Ent.IdleRPM )
        Ent:SetLimitRPM( Ent.LimitRPM )
        Ent:SetRevlimiter( Ent.Revlimiter or false )
        Ent:SetPowerBandEnd( Ent.PowerbandEnd )
        Ent:SetPowerBandStart( Ent.PowerbandStart )

        Ent:SetTurboCharged( Ent.Turbocharged )
        Ent:SetSuperCharged( Ent.Supercharged )
        Ent:SetBrakePower( Ent.BrakePower )

        Ent:SetLights_List( Ent.LightsTable or "no_lights" )

        Ent:SetBulletProofTires( Ent.BulletProofTires or false )

        Ent:SetBackfireSound( Ent.snd_backfire or "" )

        if not simfphys.WeaponSystemRegister then
            if simfphys.ManagedVehicles then
                print("[SIMFPHYS ARMED] IS OUT OF DATE")
            end
        else
            timer.Simple( 0.2, function()
                simfphys.WeaponSystemRegister( Ent )
            end )

            if (simfphys.armedAutoRegister and not simfphys.armedAutoRegister()) or simfphys.RegisterEquipment then
                print("[SIMFPHYS ARMED]: ONE OF YOUR ADDITIONAL SIMFPHYS-ARMED PACKS IS CAUSING CONFLICTS!!!")
                print("[SIMFPHYS ARMED]: PRECAUTIONARY RESTORING FUNCTION:")
                print("[SIMFPHYS ARMED]: simfphys.FireHitScan")
                print("[SIMFPHYS ARMED]: simfphys.FirePhysProjectile")
                print("[SIMFPHYS ARMED]: simfphys.RegisterCrosshair")
                print("[SIMFPHYS ARMED]: simfphys.RegisterCamera")
                print("[SIMFPHYS ARMED]: simfphys.armedAutoRegister")
                print("[SIMFPHYS ARMED]: REMOVING FUNCTION:")
                print("[SIMFPHYS ARMED]: simfphys.RegisterEquipment")
                print("[SIMFPHYS ARMED]: CLEARING OUTDATED ''RegisterEquipment'' HOOK")
                print("[SIMFPHYS ARMED]: !!!FUNCTIONALITY IS NOT GUARANTEED!!!")

                simfphys.FireHitScan = function( data ) simfphys.FireBullet( data ) end
                simfphys.FirePhysProjectile = function( data ) simfphys.FirePhysBullet( data ) end
                simfphys.RegisterCrosshair = function( ent, data ) simfphys.xhairRegister( ent, data ) end
                simfphys.RegisterCamera =
                    function( ent, offset_firstperson, offset_thirdperson, bLocalAng, attachment )
                        simfphys.CameraRegister( ent, offset_firstperson, offset_thirdperson, bLocalAng, attachment )
                    end

                hook.Remove( "PlayerSpawnedVehicle","simfphys_armedvehicles" )
                simfphys.RegisterEquipment = nil
                simfphys.armedAutoRegister = function( vehicle ) simfphys.WeaponSystemRegister( vehicle ) return true end
            end
        end

        duplicator.StoreEntityModifier( Ent, "VehicleMemDupe", VTable.Members )
    end

    hook.Run( "PlayerSpawnedVehicle", Player, Ent )

    return Ent
end


function simfphys.SetOwner( ply, entity )
    if not IsValid( entity ) or not IsValid( ply ) then return end

    if CPPI then
        if not IsEntity( ply ) then return end

        if IsValid( ply ) then
            entity:CPPISetOwner( ply )
        end
    end
end
