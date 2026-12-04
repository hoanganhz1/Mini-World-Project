local ResourceConfig = Class("ResourceConfig")
local instance

function ResourceConfig:GetInst()
  if instance == nil then
    instance = ClassList.ResourceConfig.instance()
  end
  return instance
end

function ResourceConfig:Init()
  self.localCfg = nil
  self.serverCfg = nil
end

function ResourceConfig:GetCfg()
  if self.serverCfg then
    return self.serverCfg
  else
    return self.localCfg
  end
end

function ResourceConfig:GetCfgByKey(key)
  local cfg = self:GetCfg()
  return cfg[key]
end

function ResourceConfig:SetCfgByKey(key, value)
  local cfg = self:GetCfg()
  cfg[key] = value
end

function ResourceConfig:InitCfg()
  if not self.localCfg then
    self:InitLocalCfg()
  end
  if not self.serverCfg then
    self:InitServerCfg()
  end
end

function ResourceConfig:ResetCfg()
  self.localCfg = nil
  self.serverCfg = nil
  self:InitCfg()
end

function ResourceConfig:InitLocalCfg()
  self.localCfg = {}
  self.localCfg.resourceTags = {
    {
      id = 1,
      name = GetS(16102),
      tags = {
        {
          id = 1,
          name = GetS(16279),
          tags = {
            {
              id = 1,
              name = GetS(16282)
            },
            {
              id = 2,
              name = GetS(16283)
            },
            {
              id = 3,
              name = GetS(16284)
            },
            {
              id = 4,
              name = GetS(16285)
            },
            {
              id = 5,
              name = GetS(16286)
            },
            {
              id = 6,
              name = GetS(16287)
            },
            {
              id = 7,
              name = GetS(16288)
            },
            {
              id = 16,
              name = GetS(16297)
            },
            {
              id = 17,
              name = GetS(16298)
            },
            {
              id = 19,
              name = GetS(16380)
            }
          }
        },
        {
          id = 2,
          name = GetS(16280),
          tags = {
            {
              id = 8,
              name = GetS(16289)
            },
            {
              id = 9,
              name = GetS(16290)
            },
            {
              id = 10,
              name = GetS(16291)
            },
            {
              id = 11,
              name = GetS(16292)
            },
            {
              id = 20,
              name = GetS(16381)
            },
            {
              id = 21,
              name = GetS(16382)
            },
            {
              id = 22,
              name = GetS(16383)
            },
            {
              id = 23,
              name = GetS(16384)
            },
            {
              id = 24,
              name = GetS(16385)
            },
            {
              id = 25,
              name = GetS(16386)
            },
            {
              id = 26,
              name = GetS(16387)
            },
            {
              id = 27,
              name = GetS(16388)
            }
          }
        },
        {
          id = 3,
          name = GetS(16281),
          tags = {
            {
              id = 12,
              name = GetS(16293)
            },
            {
              id = 13,
              name = GetS(16294)
            },
            {
              id = 14,
              name = GetS(16295)
            },
            {
              id = 15,
              name = GetS(16296)
            },
            {
              id = 18,
              name = GetS(16299)
            },
            {
              id = 28,
              name = GetS(16389)
            },
            {
              id = 29,
              name = GetS(16390)
            },
            {
              id = 30,
              name = GetS(16391)
            },
            {
              id = 31,
              name = GetS(16392)
            }
          }
        },
        {
          id = 4,
          name = GetS(16379),
          tags = {
            {
              id = 32,
              name = GetS(16393)
            },
            {
              id = 33,
              name = GetS(16394)
            },
            {
              id = 34,
              name = GetS(16395)
            },
            {
              id = 35,
              name = GetS(16396)
            },
            {
              id = 36,
              name = GetS(16397)
            },
            {
              id = 37,
              name = GetS(16398)
            },
            {
              id = 38,
              name = GetS(16399)
            },
            {
              id = 39,
              name = GetS(16400)
            },
            {
              id = 40,
              name = GetS(16401)
            },
            {
              id = 41,
              name = GetS(16402)
            },
            {
              id = 42,
              name = GetS(16403)
            }
          }
        }
      }
    },
    {
      id = 2,
      name = GetS(4058),
      tags = {
        {
          id = 1,
          name = GetS(16279),
          tags = {
            {
              id = 1,
              name = GetS(16282)
            },
            {
              id = 2,
              name = GetS(16283)
            },
            {
              id = 3,
              name = GetS(16284)
            },
            {
              id = 4,
              name = GetS(16285)
            },
            {
              id = 5,
              name = GetS(16286)
            },
            {
              id = 6,
              name = GetS(16287)
            },
            {
              id = 7,
              name = GetS(16288)
            },
            {
              id = 16,
              name = GetS(16297)
            },
            {
              id = 17,
              name = GetS(16298)
            },
            {
              id = 19,
              name = GetS(16380)
            }
          }
        },
        {
          id = 2,
          name = GetS(16280),
          tags = {
            {
              id = 8,
              name = GetS(16289)
            },
            {
              id = 9,
              name = GetS(16290)
            },
            {
              id = 10,
              name = GetS(16291)
            },
            {
              id = 11,
              name = GetS(16292)
            },
            {
              id = 20,
              name = GetS(16381)
            },
            {
              id = 21,
              name = GetS(16382)
            },
            {
              id = 22,
              name = GetS(16383)
            },
            {
              id = 23,
              name = GetS(16384)
            },
            {
              id = 24,
              name = GetS(16385)
            },
            {
              id = 25,
              name = GetS(16386)
            },
            {
              id = 26,
              name = GetS(16387)
            },
            {
              id = 27,
              name = GetS(16388)
            }
          }
        },
        {
          id = 3,
          name = GetS(16281),
          tags = {
            {
              id = 12,
              name = GetS(16293)
            },
            {
              id = 13,
              name = GetS(16294)
            },
            {
              id = 14,
              name = GetS(16295)
            },
            {
              id = 15,
              name = GetS(16296)
            },
            {
              id = 18,
              name = GetS(16299)
            },
            {
              id = 28,
              name = GetS(16389)
            },
            {
              id = 29,
              name = GetS(16390)
            },
            {
              id = 30,
              name = GetS(16391)
            },
            {
              id = 31,
              name = GetS(16392)
            }
          }
        },
        {
          id = 4,
          name = GetS(16379),
          tags = {
            {
              id = 32,
              name = GetS(16393)
            },
            {
              id = 33,
              name = GetS(16394)
            },
            {
              id = 34,
              name = GetS(16395)
            },
            {
              id = 35,
              name = GetS(16396)
            },
            {
              id = 36,
              name = GetS(16397)
            },
            {
              id = 37,
              name = GetS(16398)
            },
            {
              id = 38,
              name = GetS(16399)
            },
            {
              id = 39,
              name = GetS(16400)
            },
            {
              id = 40,
              name = GetS(16401)
            },
            {
              id = 41,
              name = GetS(16402)
            },
            {
              id = 42,
              name = GetS(16403)
            }
          }
        }
      }
    },
    {
      id = 3,
      name = GetS(16103),
      tags = {
        {
          id = 1,
          name = "\231\148\159\231\137\169",
          tags = {
            {
              id = 19,
              name = "\231\148\159\231\137\169\230\160\135\231\173\19011"
            },
            {
              id = 20,
              name = "\231\148\159\231\137\169\230\160\135\231\173\19012"
            },
            {
              id = 21,
              name = "\231\148\159\231\137\169\230\160\135\231\173\19013"
            },
            {
              id = 22,
              name = "\231\148\159\231\137\169\230\160\135\231\173\19014"
            },
            {
              id = 23,
              name = "\231\148\159\231\137\169\230\160\135\231\173\19015"
            }
          }
        },
        {
          id = 2,
          name = "\233\129\147\229\133\183",
          tags = {
            {
              id = 24,
              name = "\233\129\147\229\133\183\230\160\135\231\173\19016"
            },
            {
              id = 25,
              name = "\233\129\147\229\133\183\230\160\135\231\173\19017"
            },
            {
              id = 26,
              name = "\233\129\147\229\133\183\230\160\135\231\173\19018"
            },
            {
              id = 27,
              name = "\233\129\147\229\133\183\230\160\135\231\173\19019"
            },
            {
              id = 28,
              name = "\233\129\147\229\133\183\230\160\135\231\173\19020"
            }
          }
        }
      }
    }
  }
  self.localCfg.shopSeatCosts = {
    {
      id = 1,
      costType = 4,
      cost = 50
    },
    {
      id = 2,
      costType = 4,
      cost = 50
    },
    {
      id = 3,
      costType = 4,
      cost = 50
    },
    {
      id = 4,
      costType = 4,
      cost = 50
    },
    {
      id = 5,
      costType = 4,
      cost = 50
    },
    {
      id = 6,
      costType = 2,
      cost = 100
    },
    {
      id = 7,
      costType = 2,
      cost = 100
    },
    {
      id = 8,
      costType = 2,
      cost = 100
    },
    {
      id = 9,
      costType = 2,
      cost = 100
    },
    {
      id = 10,
      costType = 2,
      cost = 100
    }
  }
  self.localCfg.shopFirstPageLoopPics = {
    {
      type = 1,
      id = 48,
      name = "\232\183\179\232\189\172\228\184\147\233\162\152",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/huale01.png"),
      picId = 1
    },
    {
      type = 2,
      action = 24,
      action_url = "www.baidu.com",
      name = "\232\183\179\232\189\172\232\191\158\230\142\165",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/jiujiu02.png"),
      picId = 2
    },
    {
      type = 2,
      action = 2,
      name = "\232\183\179\232\189\172ui",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/zhognqiu03.png"),
      picId = 3
    }
  }
  self.localCfg.shopFirstPageChangelessPics = {
    {
      type = 1,
      id = 2003092,
      name = "\229\141\142\228\185\1441",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/huale01.png"),
      picId = 1
    },
    {
      type = 1,
      id = 2003093,
      name = "\229\141\142\228\185\1442",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/jiujiu02.png"),
      picId = 2
    },
    {
      type = 1,
      id = 48,
      name = "\229\141\142\228\185\1443",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/zhognqiu03.png"),
      picId = 3
    },
    {
      type = 1,
      id = 48,
      name = "\229\141\142\228\185\1444",
      picUrl = ClientUrl:GetUrlString("HttpResourceShop", "/huale01.png"),
      picId = 4
    }
  }
  self.localCfg.otherTags = {
    {
      {
        id = 0,
        name = GetS(3820)
      }
    },
    {
      {
        id = 1,
        name = GetS(3820)
      },
      {
        id = 2,
        name = GetS(3816)
      },
      {
        id = 3,
        name = GetS(3817)
      },
      {
        id = 4,
        name = GetS(6032)
      }
    },
    {
      {
        id = 1,
        name = GetS(3820)
      },
      {
        id = 2,
        name = GetS(362)
      }
    }
  }
end

function ResourceConfig:InitServerCfg()
  self.serverCfg = {}
  self.serverCfg = self.localCfg
end

function ResourceConfig:GetKindFilterConf(kind)
  local tags = self:GetCfgByKey("resourceTags") or {}
  local taglist, taglist1, taglist2, taglist3 = {}, {}, {}, {}
  table.insert(taglist1, self.localCfg.otherTags[1][1])
  for i = 1, #tags do
    if tags[i].id == kind then
      local tags1 = tags[i].tags or {}
      for j = 1, #tags1 do
        local tags2 = tags1[j].tags or {}
        for k = 1, #tags2 do
          table.insert(taglist1, tags2[k])
        end
      end
      break
    end
  end
  table.insert(taglist, taglist1)
  table.insert(taglist, self.localCfg.otherTags[2])
  table.insert(taglist, self.localCfg.otherTags[3])
  return taglist
end

function ResourceConfig:GetTagNameById(tagId)
  local tags = self:GetCfgByKey("resourceTags")
  for i = 1, #tags do
    for j = 1, #tags[i].tags do
      local aTags = tags[i].tags[j].tags
      for k = 1, #aTags do
        if aTags[k].id == tagId then
          return aTags[k].name
        end
      end
    end
  end
end
