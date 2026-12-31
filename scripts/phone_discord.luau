--!strict
-- Discord Phone App 0.9.3 (Lite): Discord on the in-game phone. Needs plugins\phone_discord.asi of the same version. Made from the "browser" mod.
-- The plugin renders the bar (690x120) and the page or menu below it (690x1086) into scripts/phone_discord/bar_<n>.jpg and
-- frame_<n>.jpg (on-screen keyboard: kb_<n>.jpg). This script shows the newest of each on the handset screen and sends input
-- back through vise.storage key "ipc" (scripts/.data/phone_discord.json). Screen technique after Bundle Vice's vice_phone.luau (MIT).
--
-- Controls: cursor = left stick / D-pad / arrows (speeds up while held), click = A / Enter, select text = hold A and move,
-- scroll = right stick / PgUp PgDn, zoom = LB / RB, back = B / Backspace (outside text fields), menu = Y (tap) / Home,
-- on-screen keyboard = X (opens by itself when A is pressed on a text field; D-pad = key to key), reload = F5,
-- close = hold B / End, put the phone away and stay in the call = hold Y (pad or keyboard). The plugin handles typing; while
-- you type, the arrows move the text cursor (event "phone_discord_keys") until Up / Down leaves the field.
--
-- Webcam for websites: the plugin sends the game picture. This script tells it when the phone's Camera app is open
-- and shows a red sign on the screen while a website uses the camera or a microphone.

local N = vise.native
local gameui = vise.gameui
local phone = gameui.phone

local W, H, BAR = 690, 1206, 120
local SPRITE = "GRAPHICS::_DRAW_SCRIPT_SPRITE_WITH_UV"
local SPRITE_SIG = "u64,u32,f32,f32,f32,f32,f32,i32,i32,i32,i32,f32,f32,f32,f32->"
local FRAME_COUNT = "0x030EFF3E882056A7" -- MISC::GET_FRAME_COUNT
local WARM, HAND_WAIT, HAND_GRACE, SETTLE = 3, 8, 1, 0.5
local SLOW, FAST, RAMP = 450, 1700, 0.7 -- cursor px/s: SLOW at first, FAST after RAMP seconds held
local SCROLL = 3000 -- px/s at full right stick (response is squared: gentle near the centre)
-- Game controls blocked while the app is open (Bundle Vice / Palmshift list).
local BLOCK = {
    0x911CB09E, 0x0DC15ADD, 0x6319DB71, 0x4403F97F, 0xB1DA5574, 0x05CA7C52, 0xAD7FCC5B, 0x1AF81D9E,
    0xA65EBAB4, 0x65F9EC5B, 0x82A9B758, 0xDEB34313, 0x43DBF61F, 0x37933367, 0xC7B5340A, 0x308588E6,
    0x22A3B800, 0x156F7119, 0xD596CFB0, 0x771D6E13, 0x7C0162C0, 0x4CF871D0,
}
-- Camera look (right stick / mouse) too, so the right stick only scrolls; free while the player aims with the phone's camera
-- (plugin event "phone_discord_look"). Control hash = joaat("INPUT_<name>").
local LOOK, no_look = {}, true
for _, name in { "LOOK_LR", "LOOK_UD", "LOOK_LEFT_ONLY", "LOOK_RIGHT_ONLY", "LOOK_UP_ONLY", "LOOK_DOWN_ONLY",
    "LOOK_BEHIND", "VEH_LOOK_LR", "VEH_LOOK_UD", "VEH_LOOK_BEHIND" } do
    table.insert(LOOK, vise.joaat("INPUT_" .. name))
end
for _, name in {
    -- LB / RB zoom here: no handbrake, weapon wheel or cover meanwhile
    "JUMP", "RELOAD", -- X = on-screen keyboard
    "ENTER", "VEH_EXIT", -- Y: holding it to leave threw passengers out of the car; a tap in a car gets out on purpose (leave_car)
    "VEH_HANDBRAKE", "VEH_HANDBRAKE_ALT", "SELECT_WEAPON", "QUICK_SELECT_WEAPON", "OPEN_WHEEL_MENU", "COVER",
    -- mouse buttons and wheel
    "ATTACK", "ATTACK2", "AIM", "MELEE_ATTACK_LIGHT", "MELEE_ATTACK_HEAVY", "VEH_ATTACK", "VEH_ATTACK2", "VEH_AIM",
    "SELECT_NEXT_WEAPON", "SELECT_PREV_WEAPON", "VEH_SELECT_NEXT_WEAPON", "VEH_SELECT_PREV_WEAPON", "VEH_NEXT_RADIO", "VEH_PREV_RADIO" } do
    table.insert(BLOCK, vise.joaat("INPUT_" .. name))
end

-- While the viewfinder is on, only looking, walking, steering and the pause menu work: Y also gets into cars, X reloads and so on.
-- The game's whole control table (858 hashes at RVA 0x6191240) without entries 0, 2-35 (look), 65-70 (move), 154-159, 165, 166 (drive), 394, 395 (pause).
local SPRINT = vise.joaat("INPUT_SPRINT")
-- While a text field has the focus (plugin event "phone_discord_keys", bit 8) or the on-screen keyboard is open, the keys type
-- and the stick picks keys: then the whole control table is blocked (ACTIONS below plus these), else W walks, P pauses and so on.
-- Esc / Start (FRONTEND_PAUSE) still pause.
local TYPING = {}
for _, name in { "MOVE_LR", "MOVE_UD", "MOVE_UP_ONLY", "MOVE_DOWN_ONLY", "MOVE_LEFT_ONLY", "MOVE_RIGHT_ONLY",
    "VEH_MOVE_LR", "VEH_MOVE_UD", "VEH_MOVE_UP_ONLY", "VEH_MOVE_DOWN_ONLY", "VEH_MOVE_LEFT_ONLY", "VEH_MOVE_RIGHT_ONLY",
    "VEH_ACCELERATE", "VEH_BRAKE", "FRONTEND_PAUSE_ALTERNATE" } do
    table.insert(TYPING, vise.joaat("INPUT_" .. name))
end
local ACTIONS = {}
for h in string.gmatch([[
    7F8D09B8D0842EDFF78D73371257E930CDC4E4E9972F8D1E970EED9EF72F6DE84CB3BBDF9FB6CB2DE8342FF25E2D66CD1F65AE1C8FFC75D6D9D0E1C0CEFD922007CE1E61F84FA74F9469BE6836423803
    9959A6F04CF871D059E9DC49360F061BCEE12B501ECA87D4465E994616639D00094A0D556340FADADB096B85B238FE0B09ADD391AC4BD4F116B3B44155B98C7DE6360A8EC75C27B07ABC6A66A5BDCD3C
    430593AA6BE9C2078A7B88333076E97C953B1C10DE794E3E16F0C00F750C8010E30CD7077DCA9C7573846677580C4473A4F1006BA7DF1D3F406ADFAE827E9EE83A87B2D8841240A9D8F73058EED15F18
    B73BCA77F19BE385733901F350BA1A7706052D117DBCD0164E42696E2B3CB3D56F59B6C12BECBDEC83809060E72B43F40B7BF12D53296B75779197FD1788C283F9781997CFD5FC773F6367B06B4B1347
    0AE696192EAB0795F1142FE480F28E958A4F8936E2B557A31C8263624FD1C57BCF8A4ECA0F39B3D4548B5C3F5FEF1B6DCF0B11DE51AA7A35462CDB2CDB8D69B87914A3DD620A6C5E293BF09CD7E7B375
    A6C6724384574AE8EFCFE6B723AE34A26BC904FC81639BEE5181713D3B24C470E3BF959BD51B784FC13A656407B8BEAFB28318C0B6F3E4FE482560EED7CAFCEFF4330038E3B41DAE5B3690F2F1301666
    FEFAB9B465D24C98CE668FED3D02848322E0F7E79785CE13F7FA2DDC0A94C4FF63A0D2587232BAB3084DFF950A51C67E658C5D4E31589AD1BD143FC6A8D423C574906321EE2804D027AD44334AA1560E
    889A626F0C97BAC73E7CF9A4AA56B926B985AA5EC7083798739D6261C2B9058A7D7CF35AC61611E639CCABD53E6AACF15E46365BE288ACC5419EB3F7107EB417043AA3B783BF2F8DDA1C059E3E99917E
    B006F3315D1BFA767B247722B872A5B8F3C8C00A9F64627B41E80497BD4D81861FEA780A3C8AB57056F84EA0876B3361F8E0F3BEB18D5F6909225611E67E1E576280BA1A0F4E369F236F4A706A924FAF
    2B48AC231D71D7AA14543465E61EDB7C24E94299C0D874E5307FC4C152F25C96E32380292FBA3F0B6C9810A52CAF327E5DBA410B4E6DCD13627C461944E7E093E78A5A3C469CE271F9EF072ABA2D22AA
    D28C446FF5B2CEFBD7991F747D51DE2464214D49A44C0F83FD8D64A754A852AAF03EE15137CDD50F585E942DF8CBAFB5A77008C5904922CB23595CEAA7DFAE8A29A5E51E25493EB3198AFC645E371EA7
    E99D2B05D648E48DBDD5830DF40AB19870B87844D8DFCAB35BED7C91F9780DFBB341E812ABE6CA704989FC43428D5F3992F5F01E6866FA3A5E38BAEB18D32FBE16C4FD80377FA74F74E9074B8A97C7EF
    12AFF52C3BD38D4307D1654C6E3C3649B9F544B0D1887B3F6777B8405572F38631CBD5FD9046260AAB8C1145FF3626FC2D79D80A413686D7EA6052C6EADF6A33DA3B1676231477F0C2159568C70BFBB8
    B2F377E8215BD5F272C288E6D5D7812880C76958C64F875DB5EEEFB7EF3A81B72277FAE9DC348A49931F4D4D8440EEEDADEAF48C4D437B2C98F5E04CE717243474DBAFDDAFF26B4E0527D70429069856
    EEC350BBF6FFA20A5A0D179FD085019CAAA3B5DEE45628F2EBF53058FFBFF1398EC920BFC4CF33222BDBA378F052622808BFEA697C3A4352272BD8BA948B3EA72574FAB0C675B8BD03DD999866AB9127
    F13835FB24F7989FF742C141D155CCCBBD2044F61AAAE62A7E30D44E88A0EB6E91B52A342732ADE46C1D0DCA0DFBE25BA5B72E59E31C6A41744AEDD71F6EEB0F109E6852184960E376D3EA05CEF1BB48
    05EEA9D096C61FDF3D1675C3C41ECEF85B3AF9E352E60A8BDD833287CBBCB0CB69723D0631DD58333F8D135105CA7C526319DB71A65EBAB4DEB343135734A944D7DE6B1E39336A4F5B48F938FB56DD5B
    091178D03224BC5521651AD63D23549AEB4130DFC7B5340A156F71196DB8C62F7C0162C0E885EF1617BEC168511040356FED71BC43CDA5B07DA48D2A9EDC8D65064D1698BDB8D6F34AF4D4733E32FCEE
    C79BDE9F171910DC44CD301B8CFFE0A178114AB3877F102708BD758C125A70E5F8480EEDE0D75B0028725E5D6B359A274530212691B043F143DBF61F308588E6FBD7B3E6D596CFB0911CB09E4403F97F
    AD7FCC5B65F9EC5BCBD5B26E110AD1D226E9DC008CC9CD4281457A1A9DA426449CA9739963898D3606C089D45BDBE841F0232A03ADB7867371E38966E1CECE4BA8F6DE6689EA3FA54685AA3360C65EB4
    F431D57A226EB1EF56B16645E4530F9E85397EB55909B64BB67162EDCD8E8A8E1560354B8E90C7BBC97792B720190AB4AC70F3113D0C19ECD72F3E29CC1075A7FD0F0C2CE4568AA1E40CE39E3A9897C1
    BC820489DCA6978E8991A70BC7D2C51BF6734E42083137B2C1339A31609A27E8F7C6DA28AD9A9C7C567FAF347E479C7B5DAFACCF4EF75BBD323AA450088C7CD4561A338781B8BC9DEBA2A41E5C220959
    C69AE7995925A10D2B88D701749EFF0CA1FE9E2AEBC60685E3FB91B3C8A1DE2058AC1355F8629909D2454F904146A03360726F50D88B47E765D70E9D79022218D996110793776CAEFD28D0F4DB16E702
    EFEC8FDEA2117C9A55AC04E5F1F9CD262B981F4F642DE0548DDDC16EB28245D765678015F88F25BED09104144CE9B3CBE4FBD04E11E590F1701DE7C49BEE9213EA083A83F8982F002C94F83EC8A381C5
    468911EE26A18F47F63A17F9CC849F511B52E5FD9FA5AD0709A92B8BD10A3A361AB89562E0C80020424BD2D2F6BB7378760A9C6F84543902E2473BF031219490B3F388BC89F3D2E00EA7F79213C42BB2
    470DC19072BAD5AA661857B3F311100C04FB81916990BDDF52D29063BC2AE312AE69478F6070D0323DA2EC1037E37FB31C559F2EE474F1509D2AEA88275685399CB4ECCED7F70F36D6C4ECDCE4130778
    62800C928BDE74436AA8A71BE1B6ED6D5484DBDD11DBBAB99805D7157630C9A19AF38793A14BA1FC01AA9FA17BF65AC89720FCEE9098AD9D7098AC738142FA924BC9DABBD2928083EB2AC491BE8593AF
    7D326951A1202C7B956C2A0E43F2959CD9C505326E9734E8295175BF0522B24341AC83D1399C661927D1C284C23D7B9EFF8109D8A8E3F467DFF812F96D1319BEEA150E72D3ECF82F5E723D8C90FA19AB
    C1989F95540B2C5C8CF90A9DF45318FBE7F89C3816661AD0253DB87FEC93548E9AC130EBC10E180ACF4B34841661FAB096E87BBF0FF17F1D398ED2570B71D43919CA70EAE3B30955BDFF3DEA2545B0DE
    D43D0ECEEAB68397675B7CE39C68CE3418987353B4F298BA014CA0445184D4DEA917D24B84B63514F3B879F153391C87EFD855C700C27653CF0B92E652BE91697851FB311007C9C50A59034EE9094BA0
    CC3E622DB40A9BDBF14FD43552C5C34AA1CD103A69B1062309BF46454FD4E55895F2F19364D044180D4C3ABA05074A9B25F525CD2FA915F5D7AF56A049C73CB2A303F46233B2A8CCE66974E679767699
    E7D49E21FFD753FB15147E75FA29AEAF8AAA0AD43E89055AF2BB78BB4DADD5C371D60860F4D1B1F8841EF93B11263883A9F2F46837D1E1CC2D184891DD4D5A04B2336A9160D394710D1CAC3ECE432E49
    D2C95F497E29E406B3FAEC5A4749630528CA46BFC231BB0F1F8EEF845418D8ABA6B769E927A5EBC0771D6E1337933367A4DB045822A3B800E624C06291E9231C2B314A1E26E9CD17AADDC975D04E9FE2
    0DC15ADDB1DA55741AF81D9E82A9B758C8722109AEB4B1DEF1111E4A639B9FC99C5E030C35FE20E36951805B3C99CA5C23B3BDBA1A0D43422F3424651533935DC1B5A276D4506299207C4592B4E49505
    C708394CCBCF42DAE98D7E56702C0B91FEC1F0C6760BE6405422A26EE0D4B4EC4A0A61B064E3D093685697D7208E912816746B2C296AFCEAD08EAF2E39112E5D13F461BB614907381CEC45DA17DA4117
    8EAE0B66D0D80FBD1AB24365096672B20722E90EC02D8EB50541FA94B2915FE0597C337F83A3CD5372E56985378D778FB3781BBE1BC42A84A1FDBCC04F754720B2F45B720A44DCA35737D14AEAFAD9BA
    BC588E2D4AE7569EC3F35F77D234FBFA7BF44E8B1DFC62AF038AC8CF2401939BE356F3E4CA856CEC0907DC759B995AE2A5EC10D8EA4222382C66CA1F3E3510F99352939DFF9D2E42148F6FD6A3C6D24E
    532DC05E619669D17043CA3E2CEB131B69CF4B1F7E8DB55CAABDB7DEE5840C9CCB73EFB957260F88BC0CA4DAB01418081C6980898E0362ED5641487B29502FE581D9D9789D7E76611CFAE93B09F2184E
    CD5E4FF4A59043295B52AEAF39CE21F84B91C57F3117B2C451B5B887A09D7E9BCBA22A8F914437C7D1ACDF77AEA8CF776140AF6C2A0D44D304F86F46034F3142663C539BB8CF12DE46493F28A5FD8EC5
    D6D489825482C19520A152171C69712E73AE2036FEDBB790F2B5002A085E9AC1ED3BB0FF8CA2E22ABBA2A41569E6224AB81A7688654E0F5E23A58864514CDF472589EFAAC0EF18711036A436C870B7ED
    DE54E22BB727B129E4FBA92E7358E790088CF0EBC1D24F928EDFFB30
]], "%x%x%x%x%x%x%x%x") do table.insert(ACTIONS, tonumber(h, 16)) end

local tile: number? = nil
local tile_icon: string? = nil
local lite = true -- Lite mode (calls & screen share disabled); updated by plugin event "phone_discord_cfg"
local last_notif_at = -10
-- Pressed tile as the game says it (plugin event "phone_tile"). Only used while VISE wrongly thinks the phone is away and drops the press.
local pressed: any = nil
vise.events.on("phone_tile", function(p: any) if type(p) == "table" then pressed = p.id end end)
vise.events.on("phone_discord_cfg", function(p: any)
    if type(p) == "table" and type(p.lite) == "boolean" then lite = p.lite end
end)
local next_try = 0
local open, block_until = false, 0
local lost_at: number? = nil -- since when the phone prop is missing from the hand
local rt: any = { id = nil, entity = nil, original = nil, attached = false, draws = 0 }
local leaving: { any } = {}
local game_count: number? = nil
local white: string? = nil
-- Picture streams from the plugin; each keeps its last few loaded pictures (newest last) and only loads when the plugin pushes a new frame.
local page = { kind = "frame", want = 1, avail = 0, pics = {} :: { any } }
local bar = { kind = "bar", want = 1, avail = 0, pics = {} :: { any } }
local full = false -- a photo or video was just taken: no bar (plugin event "phone_discord_full")
vise.events.on("phone_discord_full", function(p: any) full = type(p) == "table" and p.on == true end)
local kb = { kind = "kb", want = 1, avail = 0, pics = {} :: { any } } -- on-screen keyboard, over the lower end of the page
local next_fallback = 0
vise.events.on("phone_discord_pic", function(p: any)
    if type(p) ~= "table" or type(p.n) ~= "number" then return end
    if p.k == "frame" and p.n > page.avail then page.avail = p.n
    elseif p.k == "bar" and p.n > bar.avail then bar.avail = p.n
    elseif p.k == "kb" and p.n > kb.avail then kb.avail = p.n end
end)
local KB_H = 420
-- Plugin event; pan = px the page moves up so the text field stays visible, rows = widths of the keys. While it is open there is no
-- cursor: the chosen key is marked, and cx, cy are its middle.
local board = { open = false, pan = 0, cols = 10, rows = {} :: { { number } } }
local chosen = { row = 3, col = 1 }
local cursor_was = { x = W / 2, y = H / 2 }
local step_at = 0 -- D-pad on the keyboard: from key to key, repeats while held
local next_poll = 0
local cx, cy = W / 2, H / 2
local move_held = 0

local function key_box(row: number, col: number): (number, number, number) -- left, width, middle
    local unit, total, left = W / board.cols, 0, 0
    for i, w in board.rows[row] do
        if i < col then left += w end
        total += w
    end
    local x, w = (W - total * unit) / 2 + left * unit, board.rows[row][col] * unit
    return x, w, x + w / 2
end

local function choose(row: number, col: number)
    if #board.rows == 0 then return end
    row = math.clamp(row, 1, #board.rows)
    chosen = { row = row, col = math.clamp(col, 1, #board.rows[row]) }
    local _, _, mid = key_box(chosen.row, chosen.col)
    cx, cy = mid, H - KB_H + (row - 0.5) * KB_H / #board.rows
end

local function choose_row(row: number) -- the key right above or below
    if row < 1 or row > #board.rows then return end
    local best, dist = 1, math.huge
    for i in board.rows[row] do
        local _, _, mid = key_box(row, i)
        if math.abs(mid - cx) < dist - 0.5 then best, dist = i, math.abs(mid - cx) end
    end
    choose(row, best)
end

local function board_off()
    if board.open then cx, cy = cursor_was.x, cursor_was.y end
    board.open = false
end
local b_held = 0
local y_held, y_pad = 0, false -- math.huge = done, wait for the release
local put_away: any = nil -- { i, at0 }: presses the game's buttons that put the phone away
local a_down: any = nil -- while A is held: { x, y, dragging, next_drag, skip }
local scroll_acc = 0
-- Mouse (plugin event): what came in since the last tick. `aim` = where it points on the on-screen keyboard, which shows no cursor.
local MOUSE, NOTCH = 1.6, 160 -- picture px per mouse px (about as fast as on the desktop), scroll px per notch of the wheel
local mouse = { x = 0, y = 0, wheel = 0, at = -1 }
local aim: any = nil
local text_arrows = 0 -- arrow keys the text field uses: 1 = left and right, 2 = up, 4 = down; 8 = a text field has the focus
local arrow_moves: { [string]: boolean } = {} -- held arrow keys: does it move the phone cursor? Decided when pressed

-- IPC state written to storage
local sid = tostring(math.floor(vise.time.clock() * 1000))
local seq = 0
local q: { string } = {}
local dirty = true

-- What websites use right now (plugin event, repeated every second while anything is on)
local live = { cam = false, mic = false, at = 0 }
local cell_cam = false
local cell_lens = ""

local reopen: () -> () = function() end -- set below
local function log(s: string) vise.log("phone_discord: " .. s) end
local function native(name: string, sig: string, ...: any): any return N.call(name, sig, ...) end
local function valid(e: any): boolean return type(e) == "string" and N.handle_valid(e) end

local function send(cmd: string)
    seq += 1
    table.insert(q, seq .. " " .. cmd)
    while #q > 20 do table.remove(q, 1) end
    dirty = true
end

local function flush()
    if dirty then
        dirty = false
        vise.storage.set("ipc", { active = open, want = page.want, bwant = bar.want, kwant = kb.want, sid = sid, q = q, cam = cell_cam })
    end
end

------------------------------------------------------------ pictures

local function sprite(key: string, name: string, x: number, y: number, w: number, h: number, c: number, a: number)
    native(SPRITE, SPRITE_SIG, key, vise.joaat(name), (x + w / 2) / W, (y + h / 2) / H, w / W, h / H, 0,
        c // 65536 % 256, c // 256 % 256, c % 256, a, 0, 0, 1, 1)
end

local function make_white()
    if white ~= nil then return end
    local b = buffer.create(64)
    buffer.fill(b, 0, 255)
    local ok, key = pcall(gameui.picture_rgba, "phone_discord_white", 4, 4, b)
    white = if ok and type(key) == "string" then key else nil
end

local function release(s: any, keep: number)
    while #s.pics > keep do
        local ok, done = pcall(gameui.picture_release, s.pics[1].key)
        if ok and done == true then table.remove(s.pics, 1) else break end -- still in use: retry next tick
    end
end

-- The plugin writes <kind>_<want>.jpg; once it loads, ask for the next one.
local function poll(s: any)
    local name = "phone_discord_" .. s.kind .. (s.want % 4)
    local ok, key = pcall(gameui.picture_load, "phone_discord/" .. s.kind .. (if full then "_f" else "_") .. s.want .. ".jpg", name)
    if ok and type(key) == "string" then
        table.insert(s.pics, { key = key, name = name, full = full })
        s.want += 1
        dirty = true
        release(s, 3)
    end
end

local function paint()
    if white ~= nil then sprite(white, "phone_discord_white", 0, 0, W, H, 0x1E1F22, 255) end
    local f = page.pics[#page.pics]
    local k = kb.pics[#kb.pics]
    local pan = if board.open and k ~= nil then board.pan else 0
    local top = if f ~= nil and f.full then 0 else BAR -- the picture's own shape, so nothing jumps while a new one is on its way
    if f ~= nil then sprite(f.key, f.name, 0, top - pan, W, H - top, 0xFFFFFF, 255) end
    local b = bar.pics[#bar.pics]
    if b ~= nil and top > 0 then sprite(b.key, b.name, 0, 0, W, BAR, 0xFFFFFF, 255) end -- after the page, which can reach under it
    if board.open and k ~= nil then sprite(k.key, k.name, 0, H - KB_H, W, KB_H, 0xFFFFFF, 255) end
    if board.open then
        if white ~= nil and k ~= nil and #board.rows > 0 then -- the chosen key: blue, white edge
            local x, w = key_box(chosen.row, chosen.col)
            local h = KB_H / #board.rows
            local y = H - KB_H + (chosen.row - 1) * h
            sprite(white, "phone_discord_white", x + 2, y + 2, w - 4, h - 4, 0x5865F2, 130)
            for _, e in { { x, y, w, 4 }, { x, y + h - 4, w, 4 }, { x, y + 4, 4, h - 8 }, { x + w - 4, y + 4, 4, h - 8 } } do
                sprite(white, "phone_discord_white", e[1], e[2], e[3], e[4], 0xFFFFFF, 255)
            end
        end
    elseif white ~= nil then -- cursor: dark ring + white dot (blue while selecting)
        sprite(white, "phone_discord_white", cx - 11, cy - 11, 22, 22, 0x000000, 200)
        sprite(white, "phone_discord_white", cx - 7, cy - 7, 14, 14, if a_down ~= nil and a_down.dragging then 0x5865F2 else 0xFFFFFF, 255)
    end
end

------------------------------------------------------------ phone screen

-- phone.is_open() can turn false for good when the phone is taken out right after it was put away (the old home screen reports its
-- end late), and taps were ignored. The game's own state is right then: 9 = in use. An app opened meanwhile goes by that one.
local misreported = false
local closed_at, odd_at = 0, 0
local function phone_out(): boolean
    if phone.is_open() then misreported = false; return true end
    if open and not misreported then return false end
    local ok, state = pcall(native, "MOBILE::_GET_MOBILE_PHONE_STATE_FOR_PED", "h->i32", native("PLAYER::PLAYER_PED_ID", "->h"))
    return ok and state ~= -1 and state ~= 5 -- away, being put away
end

local function handset(): string?
    local ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then return nil end
    local model = native("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED", "h->u32", ped)
    if type(model) ~= "number" or model == 0 then return nil end
    for _, side in { "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_RIGHT_HAND", "ENTITY::_GET_ENTITY_ATTACHED_TO_PED_LEFT_HAND" } do
        local e = native(side, "h->h", ped)
        if valid(e) and native("ENTITY::GET_ENTITY_MODEL", "h->u32", e) == model then return e end
    end
    return nil
end

local function put_screen(e: string, id: number)
    native("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY", "h,i32,i32->i32", e, 0, id)
end

-- Give the phone its own screen back first, free ours a moment later (else the phone freezes).
local function give_back()
    if rt.id == nil then return end
    local safe = true
    if rt.attached and valid(rt.entity) then safe = pcall(put_screen, rt.entity, rt.original) end
    if safe then table.insert(leaving, { id = rt.id, at = vise.time.clock() + SETTLE }) end
    rt = { id = nil, entity = nil, original = nil, attached = false, draws = 0 }
end

local function free_screens()
    for i = #leaving, 1, -1 do
        if vise.time.clock() >= leaving[i].at then
            pcall(native, "GRAPHICS::_DEALLOCATE_RENDER_TARGET", "i32->", table.remove(leaving, i).id)
        end
    end
end

-- False once the phone has been out of the hand for too long (short gaps happen in animations).
local function render(): boolean
    local e = handset()
    if e == nil then
        local t = vise.time.clock()
        local since = lost_at or t
        lost_at = since
        return t - since < (if rt.attached then HAND_GRACE else HAND_WAIT)
    end
    lost_at = nil
    if rt.id ~= nil and rt.entity ~= e then give_back() end
    if rt.id == nil then
        local id = native("GRAPHICS::_ALLOCATE_RENDER_TARGET", "i32,i32,i32,b->i32", W, H, 28, false)
        if type(id) ~= "number" or id <= 0 then error("no render target") end
        rt.id, rt.entity = id, e
    end
    if rt.draws >= WARM and not rt.attached then -- first draws on a new target are lost
        local was = native("HUD::_GET_ENTITY_RENDER_TARGET_ID", "h,i32->i32", e, 0)
        if type(was) ~= "number" or was <= 0 or was == rt.id then error("phone screen not found") end
        rt.original, rt.attached = was, true
        put_screen(e :: string, rt.id)
    end
    local default = native("HUD::GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID", "->i32")
    native("HUD::SET_TEXT_RENDER_ID", "i32->", rt.id)
    local ok, why = pcall(paint)
    native("HUD::SET_TEXT_RENDER_ID", "i32->", default)
    if not ok then error(why, 0) end
    rt.draws += 1
    return true
end

------------------------------------------------------------ webcam for websites

vise.events.on("phone_discord_notif", function(p: any)
    if open or type(p) ~= "table" then return end
    local t = vise.time.clock()
    if t - last_notif_at < 4 then return end
    last_notif_at = t
    local title = if type(p.title) == "string" and #p.title > 0 then p.title else "Discord"
    local body = if type(p.body) == "string" and #p.body > 0 then p.body else "Nouveau message"
    local shown = false
    if type(gameui.notice) == "function" then
        local ok, id = pcall(gameui.notice, "card", title, body, tile_icon, 5)
        if ok and type(id) == "number" then shown = true
        else
            local ok2, id2 = pcall(gameui.notice, "toast", title, body, nil, 5)
            if ok2 and type(id2) == "number" then shown = true end
        end
    end
    if not shown and type(phone.reminder_add) == "function" then
        pcall(phone.reminder_add, title, body)
    end
end)

vise.events.on("phone_discord_live", function(p: any)
    if type(p) ~= "table" then return end
    if p.cam == true and not live.cam then dirty = true end -- a reloaded plugin has forgotten `cam`
    live = { cam = p.cam == true, mic = p.mic == true, at = vise.time.clock() }
end)

vise.events.on("phone_discord_keys", function(p: any)
    if type(p) == "table" and type(p.arrows) == "number" then text_arrows = p.arrows end
end)

vise.events.on("phone_discord_look", function(p: any) no_look = not (type(p) == "table" and p.on == false) end)

vise.events.on("phone_discord_mouse", function(p: any)
    if type(p) ~= "table" or type(p.x) ~= "number" or type(p.y) ~= "number" or type(p.wheel) ~= "number" then return end
    mouse.x += p.x
    mouse.y += p.y
    mouse.wheel += p.wheel
    mouse.at = vise.time.clock()
end)

vise.events.on("phone_discord_kb", function(p: any)
    if type(p) ~= "table" or type(p.pan) ~= "number" or type(p.cols) ~= "number" or p.cols < 1 then return end
    local rows: { { number } } = {}
    for _, line in string.split(if type(p.rows) == "string" then p.rows else "", "|") do
        local row = {}
        for _, w in string.split(line, ",") do table.insert(row, tonumber(w) or 1) end
        table.insert(rows, row)
    end
    if p.open ~= true then return board_off() end
    local first = not board.open
    if first then cursor_was = { x = cx, y = cy } end
    board = { open = true, pan = p.pan, cols = p.cols, rows = rows }
    if first then choose(3, (#(rows[3] or {}) + 1) // 2) else choose(chosen.row, chosen.col) end
end)

-- The website gets the whole game picture ("GTA VI Gameplay"), also with the phone put away. While the phone's Camera app
-- is open it gets that app's picture. The player opens it: VISE cannot open stock apps.
-- Seen in the game 2026-12-27: phone state 13 = back camera, 14 = selfie camera, and phone.is_open() stays true in both.
-- MOBILE::_IS_CELL_CAM_ACTIVE_FOR_PED and the other CELL_CAM natives always say "no" for this app.
local trip: any = nil -- camera open and the app comes back afterwards: { t, off (since when the camera is gone), back }

local function phone_camera(): string? -- "back", "selfie" or nil = the Camera app is not open
    local ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then return nil end
    local ok, state = pcall(native, "MOBILE::_GET_MOBILE_PHONE_STATE_FOR_PED", "h->i32", ped)
    return if not ok then nil elseif state == 13 then "back" elseif state == 14 then "selfie" else nil
end

local function camera_trip(dt: number, on: boolean)
    local c = trip
    c.t += dt
    if on then c.off, c.back = nil, false; return end
    if not c.back then
        c.off = c.off or c.t
        if c.t - c.off > 0.4 then c.back, c.t = true, 0 end
    -- leaving the camera can put the phone away: then the app returns when the phone is taken out again
    elseif phone.is_open() then trip = nil; if not open then reopen() end
    elseif c.t > 30 then trip = nil end
end

local function webcam(t: number)
    if t - live.at > 5 then live.cam, live.mic = false, false end -- plugin gone
    local lens = if live.cam then phone_camera() else nil
    local now = lens ~= nil
    if lens ~= nil and lens ~= cell_lens then cell_lens = lens; log("website sees the phone camera: " .. lens) end
    if now ~= cell_cam then cell_cam, dirty = now, true end
end

-- Red square at the top left: left of the Camera app's square picture, so it is not in the stream.
local function live_sign()
    if not (live.cam or live.mic) then return end
    make_white()
    if white == nil then return end
    native(SPRITE, SPRITE_SIG, white, vise.joaat("phone_discord_white"), 0.02, 0.035, 0.0125, 0.0222, 0, 224, 43, 43, 255, 0, 0, 1, 1)
end

-- "LEAVE & KEEP DISCORD  HOLD [Y]" above the game's own button hints, with a bar that fills while Y is held
local HOLD_Y = 0.8
local HINT_W, HINT_H, HINT_RIGHT, HINT_Y = 264, 40, 1880, 881 -- on a 1920x1080 screen
local hint: string? = nil
local function leave_hint()
    if hint == nil then
        local ok, k = pcall(gameui.picture_load, "phone_discord/leave.png", "phone_discord_leave")
        hint = if ok and type(k) == "string" then k else nil
    end
    if hint == nil then return end
    native(SPRITE, SPRITE_SIG, hint, vise.joaat("phone_discord_leave"), (HINT_RIGHT - HINT_W / 2) / 1920, HINT_Y / 1080,
        HINT_W / 1920, HINT_H / 1080, 0, 255, 255, 255, 255, 0, 0, 1, 1)
    make_white()
    if white == nil or y_held <= 0.1 or y_held == math.huge then return end
    local w = HINT_W * math.min(1, y_held / HOLD_Y)
    native(SPRITE, SPRITE_SIG, white, vise.joaat("phone_discord_white"), (HINT_RIGHT - HINT_W + w / 2) / 1920,
        (HINT_Y + HINT_H / 2 + 2) / 1080, w / 1920, 4 / 1080, 0, 255, 255, 255, 255, 0, 0, 1, 1)
end

-- After "hold Y": VISE has no call for it, so press what the player would. The log tells which one worked.
local AWAY = { "INPUT_GAME_MENU_CANCEL", "INPUT_FRONTEND_CANCEL", "INPUT_PHONE" }
local function phone_away(t: number)
    local p = put_away
    if #leaving > 0 or t < block_until then return end
    if not phone.is_open() then
        log("phone put away with " .. (AWAY[p.i] or "nothing"))
        put_away = nil
    elseif p.i > 0 and t < p.at0 + 0.1 then
        for pad_no = 0, 2 do native("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", pad_no, vise.joaat(AWAY[p.i]), 1) end
    elseif p.i > 0 and t < p.at0 + 1 then
        return
    elseif p.i == #AWAY then
        log("phone stays open")
        put_away = nil
    else
        p.i, p.at0 = p.i + 1, t
    end
end

------------------------------------------------------------ camera ("Take photo")

-- Plugin event "phone_discord_eye": while on, the whole screen is a viewfinder: a script camera where the phone is, a phone drawn around it. The
-- player walks as usual, the direction is ours: with the phone in the hand the game's camera hardly turns while standing, looks only ahead
-- in cars, takes no mouse and keeps looking at the phone. Walking goes by the game's camera, so eye_walk sets the direction.
local AHEAD, UP, EYE_FOV = 0.65, 0.65, 55 -- metres from the middle of the player; degrees
local PITCH_MOUSE, PITCH_STICK, PITCH_MAX = 0.0011, 1.1, 1.3 -- up and down: radians per px, per second (both times TURN), at most
local YAW_MOUSE, YAW_STICK = 0.0015, 1.1 -- sideways, the same way (0.0015 = the game's own mouse speed)
local TURN = 2
local ZOOM_MIN, ZOOM_MAX = 0.75, 8
local LOOKS = 8 -- filters: FILTERS in plugin/look.h (the plugin draws them, only inside the hole), names in tools/make_camera_frames.py
local eye: any = { on = false, cam = nil, pitch = 0, at = -1, cost = 0, shot = nil, rec = nil, ratio = 16 / 9, wide = false, a = true, b = true, frames = {},
    zoom = 1, look = 1, look_at = -1, space_at = -1 }
vise.events.on("phone_discord_eye", function(p: any)
    if type(p) ~= "table" then return end
    if type(p.ratio) == "number" and p.ratio > 0.5 then eye.ratio = p.ratio end
    eye.on, eye.at, eye.shot, eye.rec, eye.a, eye.b = p.on == true, vise.time.clock(), nil, nil, true, true
    -- buttons that are still held do nothing on the other side
    b_held, y_held = math.huge, math.huge
    a_down = { x = 0, y = 0, dragging = false, next_drag = 0, skip = true }
end)

-- Video: eye.shot = asked for or ending, eye.rec = since when it runs (plugin event "phone_discord_rec")
vise.events.on("phone_discord_rec", function(p: any)
    eye.shot = nil
    eye.rec, eye.a = if type(p) == "table" and p.on == true then vise.time.clock() else nil, true -- a held A (running) takes no photo afterwards
end)
local REC_TIME = 60 -- REC_SECONDS in record.h
local function rec_sign(t: number) -- in the phone's upper edge, outside the picture: red dot, and a bar that is full after REC_TIME
    make_white()
    if white == nil then return end
    local y, w = if eye.wide then 142 else 41, 300
    local function box(x: number, bw: number, bh: number, r: number, g: number, b: number)
        native(SPRITE, SPRITE_SIG, white, vise.joaat("phone_discord_white"), 0.5 + x / 1080 / eye.ratio, y / 1080, bw / 1080 / eye.ratio, bh / 1080, 0, r, g, b, 255, 0, 0, 1, 1)
    end
    if t % 1 < 0.6 then box(-172, 14, 14, 235, 40, 40) end
    box(0, w, 6, 70, 74, 82)
    local done = w * math.min(1, (t - eye.rec) / REC_TIME)
    box(-w / 2 + done / 2, done, 6, 235, 40, 40)
end

local function eye_pace(on: boolean) -- a held X / Shift alone does not sprint with the phone in the hand
    if on == (eye.fast == true) then return end
    eye.fast = on
    local ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if on then pcall(native, "PED::SET_PED_MIN_MOVE_BLEND_RATIO", "h,f32->", ped, 3) else pcall(native, "PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO", "h->", ped) end
end
local function eye_stand()
    eye_pace(false)
    if eye.pressed then eye.pressed = false; pcall(native, "PLAYER::RESET_PLAYER_INPUT_GAIT", "i32->", 0) end
end

local function eye_stop()
    if eye.cam == nil then return end
    eye_stand()
    pcall(native, "CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", false, false, 0, true, false, 0)
    pcall(native, "CAMERA::DESTROY_CAM", "i32,b->", eye.cam, false)
    eye.cam = nil
    local w = math.max(0.01, eye.walking)
    log(string.format("camera: viewfinder off, walked %.1f m, %.0f degrees off (the game's camera %.0f), turned %.2f rad, blocking took up to %.2f ms",
        eye.walked, math.deg(eye.wrong / w), math.deg(eye.apart / w), eye.turned, eye.cost * 1000))
    log(string.format("camera: sprint up to %.1f m/s", eye.top))
    eye.cost = 0
end

local function eye_picture(name: string): any
    if eye.frames[name] == nil then
        local ok, k = pcall(gameui.picture_load, `phone_discord/{name}.png`, `phone_discord_{name}`)
        eye.frames[name] = if ok and type(k) == "string" then k else false
    end
    return eye.frames[name]
end

local function eye_frame(name: string)
    if eye_picture(name) then
        native(SPRITE, SPRITE_SIG, eye.frames[name], vise.joaat(`phone_discord_{name}`), 0.5, 0.5, 16 / 9 / eye.ratio, 1, 0, 255, 255, 255, 255, 0, 0, 1, 1)
    end
    if eye_picture("camera_filters") then -- the filter's name, in the phone's lower edge: one row each
        native(SPRITE, SPRITE_SIG, eye.frames.camera_filters, vise.joaat("phone_discord_camera_filters"), 0.5, (if eye.wide then 936 else 1043) / 1080,
            300 / 1080 / eye.ratio, 26 / 1080, 0, 255, 255, 255, 255, 0, (eye.look - 1) / LOOKS, 1, eye.look / LOOKS)
    end
end

------------------------------------------------------------ open / close / input

local function hold_home(on: boolean)
    if tile ~= nil and type(phone.overlay_set) == "function" then
        if on then pcall(phone.overlay_set, tile, true, "Discord") else pcall(phone.overlay_set, tile, false) end
    end
end

local function close(why: string)
    if not open then return end
    open = false
    dirty = true
    eye_stop()
    eye.on, eye.pitch = false, 0
    hold_home(false)
    give_back()
    closed_at = vise.time.clock()
    block_until = closed_at + 0.3
    log("closed (" .. why .. ")")
end

local function open_app()
    open, lost_at, dirty = true, nil, true
    text_arrows = 0
    board_off()
    b_held = math.huge -- the button that opened us does nothing
    mouse.x, mouse.y, mouse.wheel = 0, 0, 0
    y_held, put_away = math.huge, nil
    a_down = { x = 0, y = 0, dragging = false, next_drag = 0, skip = true }
    hold_home(true)
    log("opened")
end

reopen = open_app

local input = vise.input
local function key(k: string): boolean local ok, d = pcall(input.just_pressed, k) return ok and d == true end
local function kdown(k: string): boolean local ok, d = pcall(input.is_down, k) return ok and d == true end
local function pad(b: string): boolean local ok, d = pcall(input.pad_just_pressed, b) return ok and d == true end
local function pdown(b: string): boolean local ok, d = pcall(input.pad_is_down, b) return ok and d == true end
local function axis(a: string): number local ok, v = pcall(input.pad_axis, a) return if ok and type(v) == "number" then v else 0 end

local function arrow(k: string, bit: number): boolean
    if not kdown(k) then arrow_moves[k] = nil; return false end
    if arrow_moves[k] == nil then arrow_moves[k] = bit32.band(text_arrows, bit) == 0 end
    return arrow_moves[k]
end

-- Mouse on the on-screen keyboard: choose the key it points at
local function aim_key(dx: number, dy: number)
    if #board.rows == 0 then return end
    aim = aim or { x = cx, y = cy }
    aim.x = math.clamp(aim.x + dx, 0, W - 1)
    aim.y = math.clamp(aim.y + dy, H - KB_H, H - 1)
    local row = math.floor((aim.y - H + KB_H) / KB_H * #board.rows) + 1
    local col = #board.rows[row]
    while col > 1 and aim.x < (key_box(row, col)) do col -= 1 end
    choose(row, col)
end

-- While filming there is no photo and no turning: X = run instead, Shift as always. Space may arrive as X of the pad too, and a moment longer
-- than the key itself: such a press does not count.
local function eye_moves(t: number): { [number]: boolean }
    local wants = {}
    if not eye.on or eye.rec == nil then return wants end
    if kdown("SPACE") then eye.space_at = t end
    if kdown("SHIFT") or pdown("X") and t - eye.space_at > 0.15 then wants[SPRINT] = true end
    return wants
end

local function wrap(a: number): number return (a + math.pi) % (2 * math.pi) - math.pi end

-- The game walks relative to its own camera, which looks somewhere else: tell it the direction in the world instead. (With the phone in the
-- hand it ignores _CAM_SET_GAMEPLAY_RELATIVE_HEADING_AND_PITCH; MOVE_LR / _UD set from here mix with the real stick and keys.)
local GAIT = "PLAYER::SIMULATE_PLAYER_INPUT_GAIT"
local function eye_walk(theirs: number, dx: number, dy: number, dt: number, t: number)
    -- ponytail: fixed keys; other walk keys go by the game's camera
    local right = axis("LX") + (if kdown("D") then 1 else 0) - (if kdown("A") then 1 else 0)
    local ahead = axis("LY") + (if kdown("W") then 1 else 0) - (if kdown("S") then 1 else 0)
    local far = math.min(1, math.sqrt(right ^ 2 + ahead ^ 2))
    if far < 0.2 then eye.since = 0; eye_stand(); return end
    local to = wrap(eye.yaw + math.atan2(-right, ahead))
    local sprint = eye_moves(t)[SPRINT] == true
    eye_pace(sprint)
    if sprint and dt > 0 then eye.top = math.max(eye.top, math.min(20, math.sqrt(dx ^ 2 + dy ^ 2) / dt)) end
    eye.since += dt
    if eye.since > 1 and math.sqrt(dx ^ 2 + dy ^ 2) > 0.3 * dt then -- for the log: does it go where it should?
        eye.wrong += dt * math.abs(wrap(math.atan2(-dx, dy) - to)); eye.apart += dt * math.abs(wrap(eye.yaw - theirs)); eye.walking += dt
    end
    -- player 0 (not PLAYER_ID: that is a long id here, and the reset faults with it), speed (1 walk, 2 run, 3 sprint; the game lowers it to what is allowed), ms, direction in radians, relative to the player?, real input ignored?
    native(GAIT, "i32,f32,i32,f32,b,b->", 0, if sprint then 3 else 2 * far, 200, to, false, true)
    eye.pressed, eye.to = true, to
end

-- true = the viewfinder is on and takes the input
local function eye_tick(dt: number, fresh: boolean): boolean
    if not eye.on then eye_stop(); return false end
    local ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if not valid(ped) then eye_stop(); return false end
    local t = vise.time.clock()
    local function stick(name: string): number -- the mouse may arrive as a right stick too
        local v = if t - mouse.at < 0.2 then 0 else axis(name)
        return v * math.abs(v)
    end
    local call = N.call :: any
    local riding = call("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false) == true
    if eye.cam == nil then eye.zoom = 1 end
    eye.zoom *= 1.15 ^ (mouse.wheel / 120)
    if not (kdown("LMB") or kdown("RMB")) then -- the mouse buttons may arrive as triggers too
        local pull = axis("RT") - axis("LT")
        if math.abs(pull) > 0.1 and not riding then eye.zoom *= math.exp(pull * 1.6 * dt) end -- in a car they drive
    end
    eye.zoom = math.clamp(eye.zoom, ZOOM_MIN, ZOOM_MAX)
    local speed = TURN / math.max(1, eye.zoom) -- the picture moves as fast at every zoom
    eye.pitch = math.clamp(eye.pitch + speed * (stick("RY") * PITCH_STICK * dt - mouse.y * PITCH_MOUSE), -PITCH_MAX, PITCH_MAX)
    local x, y, z = call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    local _, _, theirs = call("CAMERA::GET_GAMEPLAY_CAM_ROT", "i32->v3", 2) -- radians
    local heading = call("ENTITY::GET_ENTITY_HEADING", "h->f32", ped) -- radians
    local new = eye.cam == nil
    if new then eye.yaw, eye.walked, eye.turned, eye.wrong, eye.apart, eye.walking, eye.since, eye.top = theirs, 0, 0, 0, 0, 0, 0, 0
    else
        local by = -speed * (stick("RX") * YAW_STICK * dt + mouse.x * YAW_MOUSE)
        eye.yaw += by + (if riding then wrap(heading - eye.heading) else 0) -- turns with the car
        eye.turned += math.abs(by)
        eye.walked += math.sqrt((x - eye.x) ^ 2 + (y - eye.y) ^ 2)
        if riding then eye_stand() else eye_walk(theirs, x - eye.x, y - eye.y, dt, t) end
    end
    eye.x, eye.y, eye.heading = x, y, heading
    local yaw = eye.yaw
    mouse.x, mouse.y, mouse.wheel = 0, 0, 0
    if new then
        eye.cam = native("CAMERA::CREATE_CAMERA", "u32,b->i32", vise.joaat("DEFAULT_SCRIPTED_CAMERA"), true)
        if type(eye.cam) ~= "number" or eye.cam == 0 then eye.cam = nil; log("camera: no script camera"); send("back"); eye.on = false; return false end
    end
    -- ponytail: no wall check; close to a wall the camera is inside it. A raycast from the head if that is annoying
    native("CAMERA::SET_CAM_COORD", "i32,v3,b->", eye.cam, x - math.sin(yaw) * AHEAD, y + math.cos(yaw) * AHEAD, z + UP, false)
    native("CAMERA::SET_CAM_ROT", "i32,v3,i32,b->", eye.cam, eye.pitch, 0, yaw, 2, false)
    native("CAMERA::SET_CAM_FOV", "i32,f32->", eye.cam, 2 * math.deg(math.atan(math.tan(math.rad(EYE_FOV / 2)) / eye.zoom)))
    local step = (if pad("DPAD_RIGHT") or key("RIGHT") then 1 else 0) - (if pad("DPAD_LEFT") or key("LEFT") then 1 else 0)
    if step ~= 0 and t - eye.look_at > 0.15 then eye.look, eye.look_at = (eye.look - 1 + step) % LOOKS + 1, t end -- an arrow key may arrive as the d-pad too
    local filter = `filter {eye.look - 1} {if eye.wide then 1 else 0}`
    if new or filter ~= eye.filter then eye.filter = filter; send(filter) end
    if new then
        native("CAMERA::SET_CAM_ACTIVE", "i32,b->", eye.cam, true)
        native("CAMERA::RENDER_SCRIPT_CAMS", "b,b,i32,b,b,i32->", true, false, 0, true, false, 0)
        for _, name in { "camera_tall_rec", "camera_wide_rec" } do eye_picture(name) end -- loaded before they are needed
        log("camera: viewfinder on")
    end
    if fresh then
        eye_frame((if eye.wide then "camera_wide" else "camera_tall") .. (if eye.rec ~= nil then "_rec" else "")) -- other keys while filming
        if eye.rec ~= nil then rec_sign(t) end
    end

    local a, b = pdown("A") or kdown("LMB") or kdown("RETURN"), pdown("B") or kdown("RMB")
    if eye.shot ~= nil and t - eye.shot > 6 then eye.shot = nil; log("camera: no picture") end
    if t - eye.at > 0.5 and eye.shot == nil then
        local video = pad("Y") or key("V")
        if eye.rec ~= nil then
            if video or b and not eye.b then eye.shot = t; send("rec -1") end
        elseif video then eye.shot = t; send(`rec {if eye.wide then 1 else 0}`)
        elseif a and not eye.a then eye.shot = t; send(`shot {if eye.wide then 1 else 0}`)
        elseif b and not eye.b then send("back")
        elseif pad("X") or key("R") then eye.wide = not eye.wide end
    end
    eye.a, eye.b = a, b
    return true
end

-- In a car a tap on Y gets out, as without the phone (the phone keeps the game's own Y from doing it). Not yet confirmed in game.
local function leave_car(): boolean
    local ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if native("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false) ~= true then return false end
    native("TASK::TASK_LEAVE_ANY_VEHICLE", "h,i32,i32->", ped, 0, 0)
    log("tap on Y: getting out of the car")
    return true
end

local function read_input(dt: number)
    local mouse_x, mouse_y, wheel = mouse.x * MOUSE, mouse.y * MOUSE, mouse.wheel / 120
    mouse.x, mouse.y, mouse.wheel = 0, 0, 0
    if not board.open then aim = nil elseif mouse_x ~= 0 or mouse_y ~= 0 then aim_key(mouse_x, mouse_y) end
    local mx, my = axis("LX"), -axis("LY")
    local dx = (if pdown("DPAD_RIGHT") then 1 else 0) - (if pdown("DPAD_LEFT") then 1 else 0)
    local dy = (if pdown("DPAD_DOWN") then 1 else 0) - (if pdown("DPAD_UP") then 1 else 0)
    if board.open then -- D-pad or stick: from key to key
        if dx == 0 and dy == 0 and math.max(math.abs(mx), math.abs(my)) > 0.5 then
            if math.abs(mx) > math.abs(my) then dx = math.sign(mx) else dy = math.sign(my) end
        end
        mx, my = 0, 0
        local now = vise.time.clock()
        if dx == 0 and dy == 0 then step_at = 0
        elseif now >= step_at then
            aim = nil
            step_at = now + (if step_at == 0 then 0.35 else 0.09)
            if dy ~= 0 then choose_row(chosen.row + dy) else choose(chosen.row, chosen.col + dx) end
        end
    else
        mx += dx
        my += dy
    end
    if arrow("LEFT", 1) then mx -= 1 end
    if arrow("RIGHT", 1) then mx += 1 end
    if arrow("UP", 2) then my -= 1 end
    if arrow("DOWN", 4) then my += 1 end
    local mag = math.min(1, math.sqrt(mx * mx + my * my))
    move_held = if mag > 0.2 then move_held + dt else 0
    local speed = SLOW + (FAST - SLOW) * math.min(1, move_held / RAMP)
    cx = math.clamp(cx + math.clamp(mx, -1, 1) * speed * dt, 0, W - 1)
    cy = math.clamp(cy + math.clamp(my, -1, 1) * speed * dt, 0, H - 1)

    if not board.open then
        cx = math.clamp(cx + mouse_x, 0, W - 1)
        cy = math.clamp(cy + mouse_y, 0, H - 1)
    end

    local ry = if vise.time.clock() - mouse.at < 0.2 then 0 else -axis("RY") -- the mouse may arrive as a right stick too
    scroll_acc -= wheel * NOTCH
    scroll_acc += ry * math.abs(ry) * SCROLL * dt
    if key("PAGEDOWN") then scroll_acc += H * 0.8 end
    if key("PAGEUP") then scroll_acc -= H * 0.8 end
    local now = vise.time.clock()
    if math.abs(scroll_acc) >= 40 then send(`scroll {math.floor(scroll_acc)} {math.floor(cx)} {math.floor(cy)}`); scroll_acc = 0 end

    local px, py = math.floor(cx), math.floor(cy)
    -- A: tap = click, hold and move = select text
    local lmb = kdown("LMB")
    if pdown("A") or lmb then
        if a_down == nil and board.open and py >= H - KB_H then -- a key: types at once, repeats while held
            a_down = { x = px, y = py, dragging = false, next_drag = 0, skip = true, again = now + 0.45 }
            send(`key {px} {py}`)
        elseif a_down ~= nil and a_down.again ~= nil then
            if now >= a_down.again and board.open and py >= H - KB_H then
                a_down.again = now + 0.1
                send(`key {a_down.x} {a_down.y} 1`)
            end
        elseif a_down == nil then
            a_down = { x = px, y = py, dragging = false, next_drag = 0, skip = false, by = if lmb then " m" else "" } -- m: no on-screen keyboard
        elseif not a_down.skip and not a_down.dragging and math.abs(px - a_down.x) + math.abs(py - a_down.y) > 12 then
            a_down.dragging = true
            send(`down {a_down.x} {a_down.y}{a_down.by}`)
        end
        if a_down.dragging and vise.time.clock() >= a_down.next_drag then
            a_down.next_drag = vise.time.clock() + 0.06
            send(`drag {px} {py}{a_down.by}`)
        end
    elseif a_down ~= nil then
        if a_down.dragging then send(`up {px} {py}{a_down.by}`)
        elseif not a_down.skip then send(`click {a_down.x} {a_down.y}{a_down.by}`) end
        a_down = nil
    end
    if key("RETURN") then send(`enter {px} {py}`) end
    if pad("X") then send("kb") end
    if pad("RB") then send("zoom 1") end
    if pad("LB") then send("zoom -1") end
    if key("HOME") then send("home") end
    if key("F5") then send("reload") end
    if key("END") then return close("End") end
    -- Y: tap = menu (pad only, it is a letter on the keyboard), hold = leave
    local on_pad, on_key = pdown("Y"), kdown("Y")
    if on_pad or on_key then
        y_held += dt
        y_pad = on_pad
        if y_held >= HOLD_Y and y_held ~= math.huge then
            if on_key then send("untype") end -- a text field got one y
            put_away = { i = 0, at0 = 0 }
            return close("hold Y")
        end
    else
        if y_pad and y_held > 0 and y_held < 0.5 and not leave_car() then send("home") end
        y_held, y_pad = 0, false
    end
    -- B: tap = back, hold = close
    if pdown("B") or kdown("RMB") then
        if b_held ~= math.huge then b_held += dt end
        if b_held > 0.7 and b_held ~= math.huge then return close("hold B") end
    else
        if b_held > 0 and b_held <= 0.7 then send("back") end
        b_held = 0
    end
end

local function tick(dt: number)
    local t = vise.time.clock()
    if not lite and N.available() then webcam(t) end
    if not lite and N.available() and (open or trip ~= nil or live.cam) then
        local on = phone_camera() ~= nil
        if on and trip == nil then trip = { t = 0, back = false } end
        if open and on then close("phone camera") end -- never block the game's buttons in the camera: nobody could leave it
        if trip ~= nil then
            local ok, why = pcall(camera_trip, dt, on)
            if not ok then trip = nil; log("camera: " .. tostring(why)) end
        end
    end
    flush()
    if tile == nil then
        if t >= next_try then
            next_try = t + 3
            local okp, icon = pcall(gameui.picture_load, "phone_discord/icon.png", "phone_discord_icon")
            if okp and type(icon) == "string" then tile_icon = icon end
            local ok, id = pcall(phone.app_add, "phone_discord", "Discord", tile_icon)
            if ok and type(id) == "number" then tile = id; log("tile on phone") end
        end
        return
    end
    if not N.available() then close("game unavailable"); return end
    local ok, n = pcall(native, FRAME_COUNT, "->i32")
    local fresh = not (ok and n == game_count)
    if ok then game_count = n end
    if not open and t < block_until and t < closed_at + 3 and (pdown("B") or kdown("RMB")) then block_until = t + 0.3 end -- still held after "hold B": the game would put the phone away
    local wants = if open then eye_moves(t) else {}
    if open or t < block_until then
        for _, c in BLOCK do if not wants[c] then native("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, c, false) end end
        if no_look then for _, c in LOOK do native("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, c, false) end end
    end
    if open and not eye.on and (bit32.band(text_arrows, 8) ~= 0 or board.open) then
        for _, list in { ACTIONS, TYPING } do
            for _, c in list do native("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, c, false) end
        end
    end
    if open and (eye.on or t - eye.at < 0.5) then -- a little longer: the button that ended it is still down
        local clock = vise.time.clock()
        for _, c in ACTIONS do
            if not wants[c] then native("PAD::DISABLE_CONTROL_ACTION", "i32,u32,b->", 0, c, false) end
        end
        for c in wants do native("PAD::SET_CONTROL_VALUE_NEXT_FRAME", "i32,u32,f32->b", 0, c, 1) end
        eye.cost = math.max(eye.cost, vise.time.clock() - clock)
    end
    if fresh then free_screens(); if not lite then live_sign(); if open and not eye.on then leave_hint() end end end
    if put_away ~= nil then phone_away(t) end
    local taps: any = phone.app_poll(tile)
    if pressed ~= nil then
        if pressed == tile and not phone.is_open() then taps = 1 end
        pressed = nil
    end
    if not open then
        if #leaving == 0 then release(page, 0); release(bar, 0); release(kb, 0) end
        if type(taps) == "number" and taps > 0 then
            if phone_out() then
                misreported = not phone.is_open()
                open_app()
                if misreported then log("the phone was reported as put away") end
            else
                log("tap ignored: the phone is away")
            end
        elseif t > odd_at and t > block_until and (pad("A") or key("ENTER")) and phone_out() then -- for "the tile does nothing"
            odd_at = t + 2
            local okh, home = pcall(function(): any return phone.screen_state().home_active end)
            log(`A without a tap on our tile: is_open {phone.is_open()}, home {okh and home}, {math.floor(t - closed_at)} s after closing`)
        end
        flush()
        return
    end
    if not phone_out() then close("phone put away"); flush(); return end
    if not eye_tick(math.min(dt, 0.1), fresh) then read_input(math.min(dt, 0.1)) end
    if open and fresh then
        make_white()
        local fb = t >= next_fallback
        if fb then next_fallback = t + 1.0 end
        if t >= next_poll then
            next_poll = t + 0.03
            if page.avail >= page.want or fb then poll(page) end
            if bar.avail >= bar.want or fb then poll(bar) end
            if board.open and (kb.avail >= kb.want or fb) then poll(kb) end
        end
        if not render() then close("phone no longer in hand") end
    end
    flush()
end

local slow_logged = 0
vise.on_tick(function(dt: number)
    local t0 = vise.time.clock()
    local ok, why = pcall(tick, dt)
    local ms = (vise.time.clock() - t0) * 1000
    if ms > 20 and t0 - slow_logged > 5 then slow_logged = t0; log(string.format("slow tick %.0f ms", ms)) end
    if not ok then
        log("error: " .. tostring(why))
        pcall(close, "error")
        pcall(flush)
    end
end)

vise.on_unload(function(why: string)
    if why ~= "shutdown" then
        pcall(close, "script unloaded")
        pcall(flush)
        if tile ~= nil then pcall(phone.app_remove, tile) end
    end
end)
