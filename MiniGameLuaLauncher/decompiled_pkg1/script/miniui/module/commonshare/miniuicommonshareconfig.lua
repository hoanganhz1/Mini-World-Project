local MiniUICommonShareConfig = Class("MiniUICommonShareConfig")
local curShareData = {}
local sharePhotoPath = g_photo_root .. "SnapshotForShare" .. ".png"
local defaultCfg = {
  WorldCup = {
    isShowDynamtic = false,
    shareUrl = {
      [1] = "https://special.miniworldgame.com/game-share",
      [2] = "https://special.miniworldgame.com/game-share",
      [3] = "https://special.miniworldgame.com/game-share",
      [4] = "https://special.miniworldgame.com/game-share",
      [5] = "https://special.miniworldgame.com/game-share",
      [6] = "https://special.miniworldgame.com/game-share",
      [7] = "https://special.miniworldgame.com/game-share",
      [8] = "https://special.miniworldgame.com/game-share",
      [9] = "https://special.miniworldgame.com/game-share",
      [10] = "https://special.miniworldgame.com/game-share",
      [11] = "https://special.miniworldgame.com/game-share",
      [12] = "https://special.miniworldgame.com/game-share",
      [13] = "https://special.miniworldgame.com/game-share",
      [14] = "https://special.miniworldgame.com/game-share",
      [15] = "https://special.miniworldgame.com/game-share",
      [16] = "https://special.miniworldgame.com/game-share"
    },
    campaign = {
      [1] = "1",
      [2] = "1",
      [3] = "1",
      [4] = "1",
      [5] = "1",
      [6] = "1",
      [7] = "1",
      [8] = "1",
      [9] = "1",
      [10] = "1",
      [11] = "1",
      [12] = "1",
      [13] = "1",
      [14] = "1",
      [15] = "1",
      [16] = "1"
    },
    title = {
      [1] = "Welcome to Mini World",
      [2] = "Welcome to Mini World",
      [3] = "Welcome to Mini World",
      [4] = "Welcome to Mini World",
      [5] = "Welcome to Mini World",
      [6] = "Welcome to Mini World",
      [7] = "Welcome to Mini World",
      [8] = "Welcome to Mini World",
      [9] = "Welcome to Mini World",
      [10] = "Welcome to Mini World",
      [11] = "Welcome to Mini World",
      [12] = "Welcome to Mini World",
      [13] = "Welcome to Mini World",
      [14] = "Welcome to Mini World",
      [15] = "Welcome to Mini World",
      [16] = "Welcome to Mini World"
    },
    text = {
      [1] = "Come play with your friends at Mini World!",
      [2] = "Come play with your friends at Mini World!",
      [3] = "Come play with your friends at Mini World!",
      [4] = "Come play with your friends at Mini World!",
      [5] = "Come play with your friends at Mini World!",
      [6] = "Come play with your friends at Mini World!",
      [7] = "Come play with your friends at Mini World!",
      [8] = "Come play with your friends at Mini World!",
      [9] = "Come play with your friends at Mini World!",
      [10] = "Come play with your friends at Mini World!",
      [11] = "Come play with your friends at Mini World!",
      [12] = "Come play with your friends at Mini World!",
      [13] = "Come play with your friends at Mini World!",
      [14] = "Come play with your friends at Mini World!",
      [15] = "Come play with your friends at Mini World!",
      [16] = "Come play with your friends at Mini World!"
    },
    image = {
      [1] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [2] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [3] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [4] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [5] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [6] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [7] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [8] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [9] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [10] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [11] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [12] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [13] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [14] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [15] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [16] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg"
    },
    picture = {
      [1] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [2] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [3] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [4] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [5] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [6] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [7] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [8] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [9] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [10] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [11] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [12] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [13] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [14] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [15] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg",
      [16] = "https://hwimage-cdn.mini1.cn/a/20230403/8ad796f8d6e0787126d49a34150f7ccb.jpg"
    },
    deeplink = {
      url = "https://i-miniworld-creata.onelink.me/j3G1",
      pid = "client_feature",
      c = {
        [1] = "default_event",
        [2] = "default_event",
        [3] = "default_event",
        [4] = "default_event",
        [5] = "default_event",
        [6] = "default_event",
        [7] = "default_event",
        [8] = "default_event",
        [9] = "default_event",
        [10] = "default_event",
        [11] = "default_event",
        [12] = "default_event",
        [13] = "default_event",
        [14] = "default_event",
        [15] = "default_event",
        [16] = "default_event"
      },
      af_web_dp = "https://www.miniworldgame.com/",
      af_dp = "i-miniworld-creata://home",
      af_force_deeplink = true,
      deep_link_value = {
        prefix = "i-miniworld-creata",
        paths = {
          path1 = "homepage",
          path2 = {
            [1] = "WorldCupActivity",
            [2] = "WorldCupActivity",
            [3] = "WorldCupActivity",
            [4] = "WorldCupActivity",
            [5] = "WorldCupActivity",
            [6] = "WorldCupActivity",
            [7] = "WorldCupActivity",
            [8] = "WorldCupActivity",
            [9] = "WorldCupActivity",
            [10] = "WorldCupActivity",
            [11] = "WorldCupActivity",
            [12] = "WorldCupActivity",
            [13] = "WorldCupActivity",
            [14] = "WorldCupActivity",
            [15] = "WorldCupActivity",
            [16] = "WorldCupActivity"
          }
        },
        referrer = {
          channel = "activity",
          medium = "social_share",
          campaign = {
            [1] = "default_event",
            [2] = "default_event",
            [3] = "default_event",
            [4] = "default_event",
            [5] = "default_event",
            [6] = "default_event",
            [7] = "default_event",
            [8] = "default_event",
            [9] = "default_event",
            [10] = "default_event",
            [11] = "default_event",
            [12] = "default_event",
            [13] = "default_event",
            [14] = "default_event",
            [15] = "default_event",
            [16] = "default_event"
          }
        }
      }
    }
  }
}
local instance

function MiniUICommonShareConfig:GetInst()
  if instance == nil then
    instance = ClassList.MiniUICommonShareConfig.instance()
  end
  return instance
end

function MiniUICommonShareConfig:GetShareParemInfo()
  return curShareData
end

function MiniUICommonShareConfig:SetDefaultShareParemInfo(shareScene)
  if shareScene or defaultCfg[shareScene] then
    curShareData = defaultCfg[shareScene]
  end
end

function MiniUICommonShareConfig:SetShareParemInfo(shareData)
  curShareData = shareData
end

function MiniUICommonShareConfig:GetSharePhotoPath()
  return sharePhotoPath or ""
end
