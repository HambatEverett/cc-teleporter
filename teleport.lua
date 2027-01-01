local modems = {peripheral.find("modem")}
local modem
for i, v in ipairs(modems) do
  if v.isWireless() == true then
    modem = v
  end
end

local status = "Idle"

if not modem then
  status = "No modem"
else
  modem.open(1)
end

local eac = peripheral.wrap("left")
local saddle = peripheral.wrap("right")
local CHANNEL = 1
local tx, ty = term.getSize()
local paused = false

local function pingHandler()
  while true do
    local event, side, channel, replyChannel, message, distance = os.pullEvent("modem_message")
    if message == "ping" then
      local msg = eac.listPoints()
      table.insert(msg, 1, "ping response")
      print(table.concat(msg, ", "))
      modem.transmit(CHANNEL, 1, msg)
    end
  end
end

local function tpHandler()
  while true do
    local event, side, channel, replyChannel, message, distance = os.pullEvent("modem_message")
    if type(message) == "table" and message[1] == "tp-request" then
      status = "Waiting for user"
      table.remove(message, 1)
      eac.warpToPoint(message[1])
      local timeout = os.startTimer(30)
      local event, par1, par2, par3
      repeat
        event, par1, par2, par3 = os.pullEvent()
      until event == ("timer" and par1 == timeout) or event == "mouse_click" or event == "key"
      if event == "timer" then
        eac.warpToPoint("refuel")
      elseif event == "mouse_click" or event == "key" then
        saddle.capture()
        eac.warpToPoint(message[2])
        sleep(0.5)
        repeat
          sleep(0.5)
        until saddle.hasRider() == false
        eac.warpToPoint("refuel")
        status = "Refueling"
        repeat
          turtle.select(1)
          turtle.drop()
          sleep(2)
          turtle.suck()
          turtle.refuel()
        until turtle.getFuelLevel() >= 30000
        status = "Idle"
      end
    end
  end
end

local function guiHandler()
  while true do
    if paused == false then
      term.setBackgroundColor(colors.black)
      term.setTextColor(colors.white)
      term.clear()

      term.setBackgroundColor(colors.yellow)
      term.setTextColor(colors.black)
      term.setCursorPos(1,1)
      term.write(string.rep(" ",tx))
      term.setCursorPos(1,1)
      term.write("Teleporter")

      term.setCursorPos(1,2)
      term.setBackgroundColor(colors.lightGray)
      term.setTextColor(colors.black)
      term.write(string.rep(" ",tx))
      term.setCursorPos(1,2)
      term.write("Status: "..status)
      term.setCursorPos(tx-(#"Fuel: "+#tostring(turtle.getFuelLevel())),2)
      term.write("Fuel: "..turtle.getFuelLevel())
      if status == "Idle" or status == "No modem" then
        for i = 4, ty-1 do
          term.setCursorPos(2, i)
          term.setBackgroundColor(colors.gray)
          term.write(string.rep(" ",(tx/2)-3))
        end
        for i = 5, ty-2 do
          term.setCursorPos(3, i)
          term.setBackgroundColor(colors.lightGray)
          term.write(string.rep(" ",(tx/2)-5))
        end
        term.setCursorPos(8,7)
        term.setBackgroundColor(colors.lightGray)
        term.setTextColor(colors.black)
        term.write("Save")
        term.setCursorPos(6,9)
        term.write("Waypoint")
        for i = 4, ty-1 do
          term.setCursorPos((tx/2)+4, i)
          term.setBackgroundColor(colors.gray)
          term.write(string.rep(" ",(tx-2)-(tx/2+1)))
        end
        for i = 5, ty-2 do
          term.setCursorPos((tx/2)+5, i)
          term.setBackgroundColor(colors.lightGray)
          term.write(string.rep(" ",(tx-3)-(tx/2+2)))
        end
        term.setCursorPos((tx/2)+10,7)
        term.write("Warp")
        term.setCursorPos((tx/2)+8,9)
        term.write("To refuel")
      elseif status == "Waiting for user" then -- wip
        for i = 4, ty-1 do
          term.setCursorPos(2, i)
          term.setBackgroundColor(colors.gray)
          term.write(string.rep(" ",tx-4))
        end
        for i = 5, ty-2 do
          term.setCursorPos(3, i)
          term.setBackgroundColor(colors.lightGray)
          term.write(string.rep(" ",tx-5))
        end
        term.setBackgroundColor(colors.lightGray)
        term.setTextColor(colors.black)
        term.setCursorPos((tx/2)-#"Teleport",(ty/2))
      end
    end
    sleep(0.1)
  end
end

local function guiInputHandler()
  while true do
    local event, button, x, y = os.pullEvent("mouse_click")
    if status == "Idle" or status == "No modem" then
      if x >= 2 and x <= (tx/2)-2 and y >= 4 and y <= ty-1 then
        paused = true
        term.setBackgroundColor(colors.black)
        term.setTextColor(colors.white)
        term.clear()
        term.setCursorPos(1,1)
        term.write("Point name?")
        term.setCursorPos(#"Point name?"+1,1)
        local pointName = io.read()
        eac.savePoint(pointName)
        paused = false
      elseif x >= (tx/2)+2 and x <= tx-2 and y >= 4 and y <= ty-1 then
        status = "Refueling"
        eac.warpToPoint("refuel")
        redstone.setAnalogOutput("right",3)
        repeat
          turtle.select(1)
          turtle.drop()
          sleep(2)
          turtle.suck()
          turtle.refuel()
        until turtle.getFuelLevel() >= 30000

        modems = {peripheral.find("modem")}
        for i, v in ipairs(modems) do
          if v.isWireless() == true then
            modem = v
          end
        end
        if not modem then
          status = "No modem"
        else
          modem.open(1)
          status = "Idle"
        end
        redstone.setAnalogOutput("right",1)
      end
    end
  end
end

parallel.waitForAll(pingHandler, tpHandler, guiHandler, guiInputHandler)
