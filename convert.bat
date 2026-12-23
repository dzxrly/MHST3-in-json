python main.py -i "C:\Users\Aegon\Downloads\natives" -p "C:\Program Files (x86)\Steam\steamapps\common\MONSTER_HUNTER_STORIES_3_TWISTED_REFLECTION\il2cpp_dump.json" -s rszmhst3.json -o ./MHST3-in-json/natives -x "(^|/)Voxel(/|$)"
if not "%errorlevel%"=="0" exit /b %errorlevel%
move /Y ".\MHST3-in-json\natives\Enums_Internal.json" ".\MHST3-in-json\Enums_Internal.json" || exit /b 1
