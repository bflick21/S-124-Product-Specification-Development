<?xml version="1.0" encoding="ISO-8859-1"?>
<!--
  NavwarnPart.xsl
  A single NavwarnPart feature may carry multiple spatial associations:
    <NavwarnPart id="f0">
      <Point ref="p1"/>
      <Curve ref="c1"/>
      <Surface ref="s1"/>
    </NavwarnPart>
  The templates below inspect whichever child geometry elements are present and
  emit drawing instructions for each, so one feature can render as point + line,
  point + area, or any other combination.

  Template priorities:
    priority="2"  NavwarnPart[restriction=1]  — adds ApproximatePosition overlay
    priority="1"  NavwarnPart                 — general multi-geometry handler
-->
<xsl:transform xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">
  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>

  <!-- ================================================================
       Priority 2: NavwarnPart with approximate-position restriction
       Same geometry output as priority-1, but:
         - Point: adds ApproximatePosition overlay symbol
         - Surface: uses NavigationalWarningFeaturePartLine instead of dash
       ================================================================ -->
  <xsl:template match="NavwarnPart[restriction=1]" priority="2">

    <!-- Point geometry -->
    <xsl:if test="Point">
      <!-- Deduplicate: only the first NavwarnPart sharing this Point ref draws -->
      <xsl:if test="../NavwarnPart[Point/@ref = current()/Point/@ref][1]/@id = @id">
        <pointInstruction>
          <featureReference>
            <xsl:value-of select="@id"/>
          </featureReference>
          <viewingGroup>31020</viewingGroup>
          <displayPlane>UNDERRADAR</displayPlane>
          <drawingPriority>15</drawingPriority>
          <symbol reference="NavigationalWarningFeaturePart"/>
        </pointInstruction>
        <pointInstruction>
          <featureReference>
            <xsl:value-of select="@id"/>
          </featureReference>
          <viewingGroup>31020</viewingGroup>
          <displayPlane>UNDERRADAR</displayPlane>
          <drawingPriority>15</drawingPriority>
          <symbol reference="ApproximatePosition"/>
        </pointInstruction>
      </xsl:if>
    </xsl:if>

    <!-- Curve geometry -->
    <xsl:if test="Curve">
      <lineInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <lineStyleReference reference="NavigationalWarningFeaturePartLine"/>
      </lineInstruction>
    </xsl:if>

    <!-- Surface geometry (restriction style: NavigationalWarningFeaturePartLine) -->
    <xsl:if test="Surface">
      <pointInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <symbol reference="NavigationalWarningFeaturePartPoint"/>
      </pointInstruction>
      <lineInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <lineStyleReference reference="NavigationalWarningFeaturePartLine"/>
      </lineInstruction>
    </xsl:if>

  </xsl:template>

  <!-- ================================================================
       Priority 1: General NavwarnPart
       Emits drawing instructions for every geometry type present on
       this feature — Point, Curve, and/or Surface — in one pass.
       ================================================================ -->
  <xsl:template match="NavwarnPart" priority="1">

    <!-- Point geometry -->
    <xsl:if test="Point">
      <!-- Deduplicate: only the first NavwarnPart sharing this Point ref draws -->
      <xsl:if test="../NavwarnPart[Point/@ref = current()/Point/@ref][1]/@id = @id">
        <pointInstruction>
          <featureReference>
            <xsl:value-of select="@id"/>
          </featureReference>
          <viewingGroup>31020</viewingGroup>
          <displayPlane>UNDERRADAR</displayPlane>
          <drawingPriority>15</drawingPriority>
          <symbol reference="NavigationalWarningFeaturePart"/>
        </pointInstruction>
        <!-- Count badge when multiple NavwarnParts share the same Point location -->
        <xsl:variable name="sameCount"
                      select="count(../NavwarnPart[Point/@ref = current()/Point/@ref])"/>
        <xsl:if test="$sameCount &gt; 1">
          <textInstruction>
            <featureReference>
              <xsl:value-of select="@id"/>
            </featureReference>
            <viewingGroup>12210</viewingGroup>
            <displayPlane>UNDERRADAR</displayPlane>
            <drawingPriority>15</drawingPriority>
            <xsl:element name="textPoint">
              <xsl:attribute name="horizontalAlignment">Center</xsl:attribute>
              <xsl:attribute name="verticalAlignment">Top</xsl:attribute>
              <element>
                <text>
                  <xsl:value-of select="$sameCount"/>
                </text>
                <xsl:call-template name="textStyle">
                  <xsl:with-param name="style">LightMagenta</xsl:with-param>
                </xsl:call-template>
              </element>
              <offset>
                <x>0</x>
                <y>-2</y>
              </offset>
            </xsl:element>
          </textInstruction>
        </xsl:if>
      </xsl:if>
    </xsl:if>

    <!-- Curve geometry -->
    <xsl:if test="Curve">
      <lineInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <lineStyleReference reference="NavigationalWarningFeaturePartLine"/>
      </lineInstruction>
    </xsl:if>

    <!-- Surface geometry (dashed outline + interior point symbol) -->
    <xsl:if test="Surface">
      <pointInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <symbol reference="NavigationalWarningFeaturePartPoint"/>
      </pointInstruction>
      <lineInstruction>
        <featureReference>
          <xsl:value-of select="@id"/>
        </featureReference>
        <viewingGroup>31020</viewingGroup>
        <displayPlane>OVERRADAR</displayPlane>
        <drawingPriority>15</drawingPriority>
        <xsl:call-template name="simpleLineStyle">
          <xsl:with-param name="style">dash</xsl:with-param>
          <xsl:with-param name="width">0.64</xsl:with-param>
          <xsl:with-param name="colour">CHMGD</xsl:with-param>
        </xsl:call-template>
      </lineInstruction>
    </xsl:if>

  </xsl:template>

</xsl:transform>
