local auto = peripheral.wrap("left")
local sad = peripheral.wrap("right")
local chatbox = peripheral.wrap("back")

local locations = {["home"]=1,["stronghold"]=2,["spawn"]=3, ["refuel"]=4, ["loafc"]=5}
local whitelisted = "EverTheMan"

function program()
  while true do
    term.setTextColor(colors.white)
    term.setBackgroundColor(colors.black)
    term.clear()
    term.setCursorPos(1,1)
    term.write("Manticorp teleportation turtle")
    sleep(0.25)
    local event, uuid, username, message, isHidden = os.pullEvent("chat")
    local tokens = {}
    for token in message:gmatch("%S+") do
      table.insert(tokens,token:lower())
    end
    if (tokens[1] == "teleport" or tokens[1] == "tp") and username == whitelisted and #tokens > 2 then
      if turtle.getFuelLevel() < 299 then
        chatbox.sendMessage("There is currently not enough fuel to teleport safely. ("..turtle.getFuelLevel()..")", {prefix="Manti teleportation", player=whitelisted})
      elseif locations[tokens[2]] ~= nil and locations[tokens[3]] ~= nil then
        local toGo = tokens[2]
        local toWhere = tokens[3]

        auto.warpToPoint(toGo)

        term.clear()
        term.setCursorPos(1,1)
        print("click anywhere while standing")
        print("in front of the turtle to ride it")
        term.write("and get teleported")

        local event, button, x, y = os.pullEvent("mouse_click")
        sad.capture()
        auto.warpToPoint(toWhere)
        sleep(0.5)
        sad.release()
        sleep(0.5)
        auto.warpToPoint("refuel")

        if turtle.getFuelLevel() < 5999 then
          turtle.select(1)
          turtle.drop()
          sleep(2)
          turtle.suck()
          turtle.refuel()
        end
      end
    end
  end
end

program()
