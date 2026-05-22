function GetDirectionFromRotation(rotation)
    local pitchMultiplier = 0.6
    local radians = math.pi / 180
    local directionX = -math.sin(rotation.z * radians) * math.abs(math.cos(rotation.x * radians))
    local directionY = math.cos(rotation.z * radians) * math.abs(math.cos(rotation.x * radians))
    local directionZ = math.sin(rotation.x * radians) + pitchMultiplier
    return vector3(directionX, directionY, directionZ)
end

function GetRodPhysicsMultiplier(rodLevel)
    local minMultiplier = 1.0
    local maxMultiplier = 3.5
    return minMultiplier + ((maxMultiplier - minMultiplier) * ((rodLevel - 1) / 14))
end

function PerformPhysics(rodLevel, ropeObject)
    if not rodLevel then
        rodLevel = 5.0
    end

    local velocityScale = GetRodPhysicsMultiplier(rodLevel) / 5
    velocityScale = velocityScale * 50

    FreezeEntityPosition(Rod.RopeObject, false)

    local cameraRotation = GetGameplayCamRot(2)
    local throwDirection = GetDirectionFromRotation(cameraRotation)

    SetEntityHeading(Rod.RopeObject, cameraRotation.z + 90.0)
    SetEntityVelocity(
        Rod.RopeObject,
        throwDirection.x * velocityScale,
        throwDirection.y * velocityScale,
        throwDirection.z * velocityScale
    )
end

function ThrowBall(ropeObject, rodLevel)
    local playerPed = PlayerPedId()

    SetEntityCollision(ropeObject, true, true)
    SetEntityRecordsCollisions(ropeObject, true)

    local attachCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 0.0, 1.0)
    SetEntityCoords(ropeObject, attachCoords.x, attachCoords.y, attachCoords.z)
    SetEntityHeading(ropeObject, GetEntityHeading(playerPed) + 90.0)

    Wait(100)
    PerformPhysics(rodLevel, ropeObject)
end
