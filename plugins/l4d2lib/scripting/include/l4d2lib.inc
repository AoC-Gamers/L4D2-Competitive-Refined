/* *
 * =============================================================================
 * L4D2Lib.inc
 * L4D2Lib (C)2011 Confogl Team
 * =============================================================================
 *
 * This file is part of the Lgofnoc competitive L4D2 plugin suite.
 *
 * This program is free software; you can redistribute it and/or modify it under
 * the terms of the GNU General Public License, version 3.0, as published by the
 * Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
 * FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
 * details.
 *
 * You should have received a copy of the GNU General Public License along with
 * this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * As a special exception, Lgofnoc Team gives you permission to link the
 * code of this program (as well as its derivative works) to "Half-Life 2," the
 * "Source Engine," the "SourcePawn JIT," and any Game MODs that run on software
 * by the Valve Corporation.  You must obey the GNU General Public License in
 * all respects for all other code used.  Additionally, Lgofnoc Team grants
 * this exception to all derivative works. Lgofnoc defines further
 * exceptions, found in LICENSE.txt (as of this writing, version JULY-31-2007),
 * or <http://www.sourcemod.net/license.php>.
 *
 */

#if defined _l4d2lib_included
	#endinput
#endif
#define _l4d2lib_included

#define L4D2LIB_LIBRARY "l4d2lib"

/**
 * Describes a saferoom location. Can be OR'd together
 */
enum /*Saferoom*/
{
	eSaferoom_Neither = 0,
	eSaferoom_Start = 1,
	eSaferoom_End = 2,
	eSaferoom_Both = 3
};

#if !defined L4D2LIB_PROVIDER
/**
 * @brief Tells if map data is available
 * @remarks Map data should be available when any map is loaded, after OnMapStart()
 *
 * @return					True if map data is available, false if it is not.
 */
native bool L4D2_IsMapDataAvailable();

/**
 * Determines if an entity is in a start or end saferoom (based on mapinfo.txt or automatically generated info)
 *
 * @param iEntity			The entity to be checked
 * @return					eSaferoom_Neither if entity is not in any saferoom
 *							eSaferoom_Start if it is in the starting saferoom
 *							eSaferoom_End if it is in the ending saferoom
 *							eSaferoom_Start | eSaferoom_End if it is in both saferooms (probably won't happen)
 */
native int L4D2_IsEntityInSaferoom(int iEntity);

/**
 * @brief Gives the Origins of the starting saferoom area
 * @remarks Should be centered on the medkit spawns in the saferoom
 *
 * @param fOrigin			Vector to store the origins in.
 * @noreturn
 */
native void L4D2_GetMapStartOrigin(float fOrigin[3]);

/**
 * @brief Gives the Origins of the ending saferoom area
 * @remarks Should be centered on the medkit spawns in the saferoom
 *
 * @param fOrigin			Vector to store the origins in.
 * @noreturn
 */
native void L4D2_GetMapEndOrigin(float fOrigin[3]);

/**
 * @brief Gives the distance from the map start origin to the edge of the medkit spawns
 * @remarks Should be a small radius just containing medkits
 *
 * @return					Float distance from map start origin to medkits
 */
native float L4D2_GetMapStartDistance();

/**
 * @brief Gives the distance from the map start origin to the edge of the saferoom
 * @remarks Should be a larger radius, containing the spawns of all saferoom items
 *
 * @return					Float distance from map start origin to edge of saferoom
 */
native float L4D2_GetMapStartExtraDistance();

/**
 * @brief Gives the distance from the map end origin to the edge of the medkit spawns
 * @remarks Should be a small radius just containing medkits
 *
 * @return					Float distance from map end origin to medkits
 */
native float L4D2_GetMapEndDistance();

/**
 * @brief Get an Int value from the MapInfo keyvalues for the current map with a specific key
 * @remarks Mapinfo keyvalues is used to store static data about maps
 *
 * @param sKey				Key to read the value from
 * @param iDefValue			Default value to return if key is not found (default 0)
 * @return					Integer value for given key, or defvalue if key is not found
 */
native int L4D2_GetMapValueInt(const char[] sKey, const int iDefValue = 0);

/**
 * @brief Get a Float value from the MapInfo keyvalues for the current map with a specific key
 * @remarks Mapinfo keyvalues is used to store static data about maps
 *
 * @param sKey				Key to read the value from
 * @param fDefValue			Default value to return if key is not found (default 0.0)
 * @return					Float value for given key, or defvalue if key is not found
 */
native float L4D2_GetMapValueFloat(const char[] sKey, const float fDefValue = 0.0);

/**
 * @brief Get a Vector from the MapInfo keyvalues for the current map with a specific key
 * @remarks Mapinfo keyvalues is used to store static data about maps
 *
 * @param sKey				Key to read the value from
 * @param fVector			Vector to store the result in
 * @param fDefValue			Default value to use if key is not found (default NULL_VECTOR)
 * @noreturn
 */
native void L4D2_GetMapValueVector(const char[] sKey, float fVector[3], const float fDefValue[3] = NULL_VECTOR);

/**
 * @brief Get a String from the MapInfo keyvalues for the current map with a specific key
 * @remarks Mapinfo keyvalues is used to store static data about maps
 *
 * @param sKey				Key to read the value from
 * @param sReturn			String to store the result in
 * @param iMaxlength		Maximum length to write to the value String buffer
 * @param sDefValue			Default value to use if key is not found (default "")
 * @noreturn
 */
native void L4D2_GetMapValueString(const char[] sKey, char[] sReturn, int iMaxlength, const char[] sDefValue = "");

/**
 * @brief Copy a Subsection from the MapInfo keyvalues for the current map
 * @remarks Mapinfo keyvalues is used to store static data about maps
 *
 * @param hKv				KeyValues Handle to copy to
 * @param sSectionName		Name of the section to copy, or "" for the entire map
 * @noreturn
 */
native void L4D2_CopyMapSubsection(KeyValues hKv, const char[] sSectionName);

/**
 * Check the selected MapInfo file without selecting a new active map.
 *
 * @param map       Top-level map name, e.g. "c7m1_docks".
 * @return          True if the file contains this map, even if it is not running.
 */
native bool L4D2_IsMapDataAvailableByName(const char[] map);

/**
 * Read an integer from a named map in the selected MapInfo file.
 *
 * @param map       Top-level map name.
 * @param key       Key within the map.
 * @param fallback  Value for an unavailable map or missing key.
 * @return          Configured integer or fallback.
 */
native int L4D2_GetMapValueIntByName(const char[] map, const char[] key, int fallback = 0);

/**
 * Read a float from a named map in the selected MapInfo file.
 *
 * @param map       Top-level map name.
 * @param key       Key within the map.
 * @param fallback  Value for an unavailable map or missing key.
 * @return          Configured float or fallback.
 */
native float L4D2_GetMapValueFloatByName(const char[] map, const char[] key, float fallback = 0.0);

/**
 * Read a vector from a named map in the selected MapInfo file.
 *
 * @param map       Top-level map name.
 * @param key       Key within the map.
 * @param value     Output vector.
 * @param fallback  Value for an unavailable map or missing key.
 */
native void L4D2_GetMapValueVectorByName(const char[] map, const char[] key, float value[3], const float fallback[3] = NULL_VECTOR);

/**
 * Read a string from a named map in the selected MapInfo file.
 *
 * @param map       Top-level map name.
 * @param key       Key within the map.
 * @param value     Output buffer.
 * @param size      Buffer size including the terminator.
 * @param fallback  Value for an unavailable map or missing key.
 */
native void L4D2_GetMapValueStringByName(const char[] map, const char[] key, char[] value, int size, const char[] fallback = "");

/**
 * Copy the children of a named map's subsection in the selected MapInfo file.
 *
 * @param map       Top-level map name.
 * @param dest      Caller-owned KeyValues at the destination position.
 * @param section   Subsection within the map, or "" for the entire map.
 * @return          True if found. Failure leaves the destination unchanged.
 */
native bool L4D2_CopyMapSubsectionByName(const char[] map, KeyValues dest, const char[] section);

public SharedPlugin __pl_l4d2lib =
{
	name = L4D2LIB_LIBRARY,
	file = "l4d2lib.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d2lib_SetNTVOptional()
{
	MarkNativeAsOptional("L4D2_IsMapDataAvailable");
	MarkNativeAsOptional("L4D2_IsEntityInSaferoom");
	MarkNativeAsOptional("L4D2_GetMapStartOrigin");
	MarkNativeAsOptional("L4D2_GetMapEndOrigin");
	MarkNativeAsOptional("L4D2_GetMapStartDistance");
	MarkNativeAsOptional("L4D2_GetMapStartExtraDistance");
	MarkNativeAsOptional("L4D2_GetMapEndDistance");
	MarkNativeAsOptional("L4D2_GetMapValueInt");
	MarkNativeAsOptional("L4D2_GetMapValueFloat");
	MarkNativeAsOptional("L4D2_GetMapValueVector");
	MarkNativeAsOptional("L4D2_GetMapValueString");
	MarkNativeAsOptional("L4D2_CopyMapSubsection");
	MarkNativeAsOptional("L4D2_IsMapDataAvailableByName");
	MarkNativeAsOptional("L4D2_GetMapValueIntByName");
	MarkNativeAsOptional("L4D2_GetMapValueFloatByName");
	MarkNativeAsOptional("L4D2_GetMapValueVectorByName");
	MarkNativeAsOptional("L4D2_GetMapValueStringByName");
	MarkNativeAsOptional("L4D2_CopyMapSubsectionByName");
}
#endif
#endif
