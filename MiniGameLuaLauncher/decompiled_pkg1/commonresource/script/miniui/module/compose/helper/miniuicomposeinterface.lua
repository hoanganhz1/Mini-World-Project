_G.MiniUIComposePageIndex = {
  craft = 1,
  item_repair = 2,
  rune_identify = 3,
  rune_inlay = 4,
  rune_compound = 5
}

function IsEnableMiniUIComposeTest()
  return true
end

local UseNew = true

function OpenCraftUIByBlockId(blockid)
  if IsEnableMiniUIComposeTest() then
    UIPackage:addPackage("miniui/miniworld/common")
    UIPackage:addPackage("miniui/miniworld/c_ingame")
    UIPackage:addPackage("miniui/miniworld/c_miniwork")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/compose"
    })
    if not UseNew then
      if blockid == 800 then
        GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/compose", "MiniUIComposeMain", {
          show = {1, 2},
          defaultType = 1,
          level = 1,
          fromId = blockid
        })
      elseif blockid == 797 then
        GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/compose", "MiniUIComposeMain", {
          show = {1, 2},
          defaultType = 1,
          level = 4,
          fromId = blockid
        })
      end
    elseif blockid == 797 or blockid == 800 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/QQMusicPlayer"
      })
      GetInst("MiniUIManager"):OpenUI("ToolBoxFrame", "miniui/miniworld/adventure/", "ToolBoxFrameAutoGen", {id = blockid})
    end
  elseif blockid == 800 then
    GetInst("UIManager"):Open("CraftSelectMenu", {
      show = {1},
      defaultType = 1,
      level = 1
    })
  elseif blockid == 824 then
    GetInst("UIManager"):Open("CraftSelectMenu", {
      show = {1, 4},
      defaultType = 1,
      level = 2
    })
  elseif blockid == 833 then
    GetInst("UIManager"):Open("CraftSelectMenu", {
      show = {
        1,
        5,
        3,
        4
      },
      defaultType = 1,
      level = 3
    })
  elseif blockid == 797 then
    GetInst("UIManager"):Open("CraftSelectMenu", {
      show = {
        1,
        4,
        5,
        3,
        2
      },
      defaultType = 1,
      level = 4
    })
  end
end

function OpenFuseTableByBlockId(blockid)
  if blockid ~= 785 then
    return
  end
  if IsEnableMiniUIComposeTest() then
    GetInst("MiniUIScheduler"):regGloabel(function()
      UIPackage:addPackage("miniui/miniworld/common")
      UIPackage:addPackage("miniui/miniworld/c_ingame")
      UIPackage:addPackage("miniui/miniworld/c_miniwork")
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_innerCommon",
        "miniui/miniworld/compose"
      })
      GetInst("MiniUIManager"):OpenUI("main_rune", "miniui/miniworld/compose", "MiniUIRuneMain", {fromId = blockid})
    end, 0, 0, 0.1, false)
  end
end

function OpenCraftUIByItemId(itemID)
  if IsEnableMiniUIComposeTest() then
    UIPackage:addPackage("miniui/miniworld/common")
    UIPackage:addPackage("miniui/miniworld/c_ingame")
    UIPackage:addPackage("miniui/miniworld/c_miniwork")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/compose"
    })
    if blockid == 800 then
      GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/compose", "MiniUIComposeMain", {
        show = {1, 2},
        defaultType = 1,
        level = 1,
        fromId = blockid
      })
    elseif blockid == 797 then
      GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/compose", "MiniUIComposeMain", {
        show = {1, 2},
        defaultType = 1,
        level = 4,
        fromId = blockid
      })
    end
  else
    if itemID == 11613 then
      GetInst("UIManager"):Open("Craft", {level = 1})
    elseif itemID == 11614 then
      GetInst("UIManager"):Open("Craft", {level = 2})
    elseif itemID == 11615 then
      GetInst("UIManager"):Open("Craft", {level = 3})
    elseif itemID == 11616 then
      GetInst("UIManager"):Open("Craft", {level = 4})
    end
    HideAllFrame("Craft", true)
  end
end
