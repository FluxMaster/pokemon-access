-- pokeemerald-expansion

-- TYPE_FAIRY = 19; rse.lua summary sheet maps row i to 0xFB00+i
chars[0xFB13] = message.translate("fairy")

-- modern gcc: at ROM_RENDER_TEXT, char is r2, printer is r4, char ptr is r1
function render_text()
local func_address = memory.getregister("r15")
local current_char = memory.getregister("r2")
baseOffset = memory.getregister("r4")
local window = get_window_header(memory.readbyte(baseOffset+4), false)
if not text_window[window.id] then
text_window[window.id] = fill_window(get_window(window.id))
end
local char_x = memory.readbyte(baseOffset+8)
local char_y = memory.readbyte(baseOffset+9) +8
local pos = get_window_pixel_address(get_window(window.id, false), char_x, char_y)
if current_char < 0xFA then
if current_char > 0xF7 then
text_window[window.id][pos] = current_char *0x100 + memory.readbyte(memory.getregister("r1") +1)
if current_char == 0xF8 then
ignore_bitmap = true
end
else
if func_address == ROM_RENDER_BRAILLE_TEXT +2 then
text_window[window.id][pos] = bit.bor(current_char, 0xFA00)
else
text_window[window.id][pos] = current_char
end
end
unread_text = true
elseif current_char == 0xFE and func_address == ROM_RENDER_BRAILLE_TEXT +2 then
text_window[window.id][pos] = 0xFA00
elseif current_char == 0xFA
or current_char == 0xFB
or (current_char == 0xFC and memory.readbyte(memory.getregister("r1") +1) == 9)
or current_char == 0xFF then
if unread_text then
want_read = true
unread_text = false
end
end
end

local doubles_hp_offset = BATTLEMON_SIZE * 2

function get_enemy_health()
local lines = get_window_screen().lines
if lines[26]:match(translate(0xF905)) then
local current = memory.readword(RAM_CURRENT_ENEMY_HEALTH)
local total = memory.readword(RAM_MAX_ENEMY_HEALTH)
return string.format("%0.2f%%", current/total*100)
else
local output_hp = ""
local name = get_in_doubles(1)
if name ~= nil then
output_hp = output_hp .. name
local current = memory.readword(RAM_CURRENT_ENEMY_HEALTH)
local total = memory.readword(RAM_MAX_ENEMY_HEALTH)
output_hp = output_hp .. string.format(" %0.2f%%; ", current/total*100)
end
name = get_in_doubles(3)
if name ~= nil then
output_hp = output_hp .. name
local current = memory.readword(RAM_CURRENT_ENEMY_HEALTH + doubles_hp_offset)
local total = memory.readword(RAM_MAX_ENEMY_HEALTH + doubles_hp_offset)
output_hp = output_hp .. string.format(" %0.2f%%; ", current/total*100)
end
return output_hp
end
end

function get_player_health()
local lines = get_window_screen().lines
if lines[102]:match("/") then
return trim(lines[102])
elseif lines[103]:match("/") then
return trim(lines[103])
else
local output_hp = ""
local name = get_in_doubles(0)
if name ~= nil then
output_hp = output_hp .. name
local current = memory.readword(RAM_CURRENT_HEALTH)
local total = memory.readword(RAM_MAX_HEALTH)
output_hp = output_hp .. string.format(" %d/%d; ", current, total)
end
name = get_in_doubles(2)
if name ~= nil then
output_hp = output_hp .. name
local current = memory.readword(RAM_CURRENT_HEALTH + doubles_hp_offset)
local total = memory.readword(RAM_MAX_HEALTH + doubles_hp_offset)
output_hp = output_hp .. string.format(" %d/%d; ", current, total)
end
return output_hp
end
end

function get_gate_rotation_info(x, y, dir)
local base
if dir == UP then
base = ROM_ROTATING_GATES_ROTATION_INFO_NORTH
elseif dir == DOWN then
base = ROM_ROTATING_GATES_ROTATION_INFO_SOUTH
elseif dir == LEFT then
base = ROM_ROTATING_GATES_ROTATION_INFO_WEST
elseif dir == RIGHT then
base = ROM_ROTATING_GATES_ROTATION_INFO_EAST
end
return memory.readbyte(base + y *4 + x)
end
