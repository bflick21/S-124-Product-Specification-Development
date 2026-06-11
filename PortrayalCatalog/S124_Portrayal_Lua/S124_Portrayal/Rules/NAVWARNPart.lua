-- NAVWARNPart.lua
-- A single NavwarnPart feature may carry multiple spatial associations, e.g. a point AND a surface:
--     NavwarnPart -> { Point, Surface }
-- Rather than dispatching on the single feature.PrimitiveType (which only reflects the first
-- association), this rule inspects every spatial association present and emits drawing instructions
-- for each geometry type, so one feature can render as point + area, point + line, etc.
-- This mirrors PortrayalCatalog/Rules/NavwarnPart.xsl (the enhanced multi-geometry XSLT).
function NavwarnPart(feature, featurePortrayal, contextParameters)
    local featureName = GetFeatureName(feature, contextParameters)
    if (featureName) then
        featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:UnderRADAR;FontColor:CHBLK;LocalOffset:5,0;')
        featurePortrayal:AddTextInstruction(EncodeString(featureName), 26, 24, 31020, 9)
        -- Reset localOffset
        featurePortrayal:AddInstructions('LocalOffset:0,0;')
    end

    -- Determine which geometry types this feature carries (presence-based, like the XSLT's
    -- <xsl:if test="Point|Curve|Surface">). Keep the point association for the de-duplication test.
    local pointSpatialAssociation = nil
    local hasCurve = false
    local hasSurface = false

    for _, spatialAssociation in ipairs(feature.SpatialAssociations) do
        local spatialType = spatialAssociation.SpatialType
        if spatialType == SpatialType.Point and pointSpatialAssociation == nil then
            pointSpatialAssociation = spatialAssociation
        elseif spatialType == SpatialType.Curve or spatialType == SpatialType.CompositeCurve then
            hasCurve = true
        elseif spatialType == SpatialType.Surface then
            hasSurface = true
        end
    end

    local drewSomething = false

    -- Point geometry
    if pointSpatialAssociation then
        local associatedFeatures = pointSpatialAssociation:GetAssociatedFeatures()

        -- Only output a drawing instruction if this NavwarnPart is the first one sharing this point.
        if associatedFeatures[1].ID == feature.ID then
            featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:UnderRADAR;PointInstruction:NAVWARNF')

            if feature.restriction == 1 then
                featurePortrayal:AddInstructions ("PointInstruction:APROXPOS")
            end

            -- If more than one NavwarnPart shares this location output the count as text
            if #associatedFeatures > 1 then
                featurePortrayal:AddInstructions ("ViewingGroup:10;DisplayPlane:UnderRADAR;LocalOffset:0,-2;FontSize:10;FontColor:CHMGD;FontWeight:Medium;FontSlant:Upright;FontProportion:MonoSpaced;TextAlignVertical:Top;TextAlignHorizontal:Center")
                featurePortrayal:AddTextInstruction (tostring (#associatedFeatures), 10, 15, 31020, 15, false)
            end

            drewSomething = true
        end
    end

    -- Curve geometry
    if hasCurve then
        featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:OverRADAR;LineInstruction:NAVWARNL')
        drewSomething = true
    end

    -- Surface geometry
    if hasSurface then
        featurePortrayal:AddInstructions('ViewingGroup:31020;DrawingPriority:15;DisplayPlane:OverRADAR;PointInstruction:NAVWARNP')

        if feature.restriction == 1 then
            featurePortrayal:AddInstructions ("LineInstruction:NAVWARNL")
        else
            featurePortrayal:SimpleLineStyle('dash',0.64,'CHMGD')
            featurePortrayal:AddInstructions('LineInstruction:_simple_')
        end

        drewSomething = true
    end

    -- Nothing rendered (e.g. a duplicate point with no other geometry): emit an explicit
    -- NullInstruction so the feature is not picked up by the Default rule.
    if not drewSomething then
        featurePortrayal:AddInstructions ("NullInstruction")
    end
end
