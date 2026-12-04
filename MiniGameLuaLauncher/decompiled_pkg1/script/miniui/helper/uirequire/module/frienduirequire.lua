local FriendUIRequire = Class("FriendUIRequire")

function FriendUIRequire:Init()
end

function FriendUIRequire:GetStartUpRequires()
  return nil
end

function FriendUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/ChatBubbles/ChatBubbleMgr.lua",
    "miniui/module/ChatBubbles/ChatBubbleService.lua",
    "miniui/module/Chat/ChatConfig.lua"
  }
  return list
end

function FriendUIRequire:GetEnterLobbyRequires()
  return nil
end

function FriendUIRequire:GetMapLoadingRequires()
  local list = {
    "miniui/module/OnlineFriend/OnlineFriendDataMgr.lua"
  }
  return list
end

function FriendUIRequire:GetUIModuleRequires()
  local list = {
    OnlineFriend = "miniui/module/OnlineFriend",
    main_userinfocard = "miniui/module/main_userinfocard",
    main_addfriend = "miniui/module/main_addfriend",
    main_invite = "miniui/module/userinteract/main_invite",
    ChatBubble = "miniui/module/ChatBubbles",
    ChatEmoji = "miniui/module/ChatEmoji",
    chat_view = "miniui/module/Chat/chat_view",
    emoji_SelectView = "miniui/module/Chat/emoji_SelectView",
    shortcut_SelectView = "miniui/module/Chat/shortcut_SelectView"
  }
  return list
end

function FriendUIRequire:GetUIModuleExtraRequires()
  local list = {
    ChatBubble = {
      "miniui/module/ChatBubbles/ChatBubbleMgr.lua",
      "miniui/module/ChatBubbles/ChatBubbleService.lua"
    }
  }
  return list
end
