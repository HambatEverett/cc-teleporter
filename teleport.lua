local modems = {peripheral.find("modem")}
local modem
for i, v in ipairs(modems) do
  if v.isWireless() == true then
    modem = v
  end
end
local eac = peripheral.wrap("left")
local saddle = peripheral.wrap("right")
local CHANNEL = 1
local pasued = true

modem.open(1)

local function pingHandler()
  while true do
    print("hey")
    local event, side, channel, replyChannel, message, distance = os.pullEvent("modem_message")
    print("hey")
    if message == "ping" then
      local msg = eac.listPoints()
      table.insert(msg, 1, "ping response")
      print(table.concat(msg, ", "))
      modem.transmit(CHANNEL, 1, msg)
    end
  end
end

local function tpHandler() -- wip
  while true do
    local event, side, channel, replyChannel, message, distance = os.pullEvent("modem_message")
    print("Hi")
    if type(message) == "table" and message[1] == "tp-request" then --encrypt this
      print("Hi 2")
      table.remove(message, 1)
      eac.warpToPoint(message[1])
      os.startTimer(20)
      local event, par1, par2, par3 = os.pullEvent()
      if event == "timer" then
        eac.warpToPoint("refuel")
        print("timed out")
      elseif event == "mouse_click" elseif event == "key" then
        saddle.capture()
        eac.warpToPoint(message[2])
        sleep(0.5)
        repeat
          sleep(0.5)
        until saddle.hasRider() == false
        eac.warpToPoint("refuel")
        turtle.select(1)
        turtle.drop()
        sleep(2)
        turtle.suck()
        turtle.refuel()
      end
    end
  end
end

local function guiHandler()
  while true do
    sleep(0.1)
  end
end

parallel.waitForAll(pingHandler, tpHandler)
