-- NAVWARNAreaAffected.lua
-- A NavwarnAreaAffected feature may carry more than one geometry (e.g. a point AND a surface).
-- Inspect every spatial association present and emit the warning symbol for each, rather than
-- dispatching only on the first geometry (feature.PrimitiveType). Mirrors the per-primitive
-- handling in PortrayalCatalog/Rules/NavwarnAreaAffected.xsl, extended to multiple geometries.
function NavwarnAreaAffected (feature, featurePortrayal, contextParameters)
    local hasPoint = false
    local hasSurface = false

    for _, spatialAssociation in ipairs(feature.SpatialAssociations) do
        local spatialType = spatialAssociation.SpatialType
        if spatialType == SpatialType.Point then
            hasPoint = true
        elseif spatialType == SpatialType.Surface then
            hasSurface = true
        end
    end

    -- Point geometry
    if hasPoint then
        featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:UnderRADAR;PointInstruction:NAVWARNF')
    end

    -- Surface geometry
    if hasSurface then
        featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:UnderRADAR;PointInstruction:NAVWARNF')
    end
end
