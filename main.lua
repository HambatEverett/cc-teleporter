local winlib = require("winlib")
local CHANNEL = 1
local ENCRYPTION = 12345
--[[
finish later when you have access to documentation

local function encrypt(str)
  local output = {}
  for i = 1, #str do
    print(string.sub(ENCRYPTION, math.mod(i, #tostring(ENCRYPTION))))
    local character = string.byte(string.sub(str, i))
    table.insert(output, character)
  end
end
encrypt("hey")
]]

local function main()
  local modem = peripheral.find("modem")
  local step = 1
  modem.open(CHANNEL)

  modem.transmit(CHANNEL, CHANNEL, "ping") -- make this encrypted

  local event, side, channel, replyChannel, message, distance
  repeat
    event, side, channel, replyChannel, message, distance = os.pullEvent("modem_message")
  until type(message) == "table" and message[1] == "ping response"
  table.remove(message, 1)

  for i = #message, 1, -1 do
    if message[i] == "refuel" then
      table.remove(message, i)
    end
  end

  local from
  local where
  
  winlib.newWindow(90,10+((((#message+1)*9)+12)/2),150,((#message+1)*10)+12, "Teleport")
  winlib.newChild("tp_from","Teleport",5,10,0.8,true,0xbe38f3,"text","TP From:",false)

  for i, v in ipairs(message) do
    winlib.newChild("tp-obj-"..i,"Teleport",5,(i+1)*10,0.8,false,0x000000,"text",v,true)
  end

  repeat
    local event, key, selWin, selChi = os.pullEvent("child_pressed")
    if key == keys.enter and windows[selWin][9] == "Teleport" then
      from = winlib.getChildInfo(1, selChi, "field")
      step = 2
    end
  until step == 2
  winlib.deleteWindow("Teleport",true,2)
  winlib.modifyWindow("Teleport", 90,10+((((#message+2)*9)+12)/2),150,((#message+2)*10)+12, "Teleport")
  winlib.modifyChild("Teleport", "tp_from", "_", "_", "_", "_", "_", "Tp From: "..from, "_")
  winlib.newChild("tp_where","Teleport",5,20,0.8,true,0xbe38f3,"text","TP To:",false)
  
  for i, v in ipairs(message) do
    winlib.newChild("tp-obj",1,5,(i+2)*10,0.8,false,0x000000,"text",v,true)
  end

  repeat
    local event, key, selWin, selChi = os.pullEvent("child_pressed")
    if key == keys.enter and windows[selWin][9] == "Teleport" then
      where = winlib.getChildInfo(1, selChi, "field")
      step = 3
    end
  until step == 3

  winlib.deleteWindow("Teleport",true)
  winlib.modifyWindow("Teleport",10+((string.len("Teleporting to "..where.." from "..from)*4)/2),20,(string.len("Teleporting to "..where.." from "..from)*3.8),20,"_")
  winlib.newChild("okay_im_doing","Teleport", 2, 10, 0.7, true, 0xbe38f3, "text", "Teleporting to "..where.." from "..from,"false")
  sleep(1.5)
  winlib.deleteWindow("Teleport")
  modem.transmit(CHANNEL, CHANNEL, {"tp-request", from, where})
end
-- winlib.newChild(name, id, rx, ry, w, h, col, objType, field, selectable)
parallel.waitForAny(main, winlib.inputHandler)
