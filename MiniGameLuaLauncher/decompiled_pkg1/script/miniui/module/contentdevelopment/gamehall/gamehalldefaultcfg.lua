local GameHallDefaultCfg = {
  projects = {
    list = {
      {
        id = 1,
        frameId = 1,
        useState = 1,
        name = "\228\191\157\229\186\149\230\150\185\230\161\136",
        abKey = "client_default_zhang"
      }
    }
  },
  frames = {
    list = {
      {
        id = 1,
        funcShowState = {
          lastTime = 1,
          teamUp = 1,
          createRoom = 1
        },
        tabs = {
          {
            name = "\229\134\146\233\153\169\229\136\155\233\128\160$55389",
            index = 1,
            showState = 1,
            moduleId = 1,
            iconId = 1,
            RptCompID = "Adventure_Create"
          },
          {
            name = "\229\176\143\230\184\184\230\136\143$55446",
            index = 6,
            showState = 1,
            moduleId = 2,
            iconId = 6,
            RptCompID = "Smallgame"
          }
        }
      }
    }
  },
  contents = {
    list = {
      {
        id = 1,
        RptCardID = "Adventure_Create",
        a_tips = "\229\134\146\233\153\169\229\136\155\233\128\160$55389",
        secondTabIDs = {
          {
            secondTabId = 5000,
            b_tips = "\229\134\146\233\153\169\229\136\155\233\128\160-\230\136\191\233\151\180"
          }
        },
        spreadContentId = 1
      },
      {
        id = 2,
        a_tips = "\229\176\143\230\184\184\230\136\143$55446",
        secondTabIDs = {
          {
            secondTabId = 7000,
            b_tips = "\231\131\173\233\151\168$55196"
          },
          {
            secondTabId = 7001,
            b_tips = "\229\133\168\233\131\168$28802"
          }
        },
        spreadContentId = 0,
        RptCardID = "Smallgame"
      }
    }
  },
  cards = {
    list = {
      {
        id = 1,
        style = 0,
        _tip = "\229\156\176\229\155\190\229\136\134\229\143\145\231\187\188\229\144\136-\229\156\176\229\155\190\229\141\161\231\137\135\230\160\183\229\188\143",
        useState = {
          mapName = 1,
          authorName = 1,
          kind = 1,
          tag = 1,
          hotPoint = 0,
          playerCount = 1,
          playingCount = 1,
          recommendReason = 1,
          trend = 1,
          wire = 0
        }
      },
      {
        id = 2,
        style = 1,
        _tip = "\230\142\146\232\161\140\230\166\156-\229\156\176\229\155\190\229\141\161\231\137\135\230\160\183\229\188\143",
        useState = {
          mapName = 1,
          authorName = 1,
          kind = 0,
          tag = 0,
          hotPoint = 1,
          playerCount = 1,
          playingCount = 1,
          recommendReason = 0,
          trend = 1,
          wire = 0
        }
      },
      {
        id = 3,
        style = 0,
        _tip = "\229\156\176\229\155\190\229\136\134\229\143\145\229\136\134\231\177\187-\229\156\176\229\155\190\229\141\161\231\137\135\230\160\183\229\188\143",
        useState = {
          mapName = 1,
          authorName = 1,
          kind = 0,
          tag = 0,
          hotPoint = 1,
          playerCount = 1,
          playingCount = 1,
          recommendReason = 1,
          trend = 1,
          wire = 0
        }
      },
      {
        id = 4,
        style = 0,
        _tip = "\231\178\190\233\128\137-\229\156\176\229\155\190\229\141\161\231\137\135\230\160\183\229\188\143",
        useState = {
          mapName = 1,
          authorName = 1,
          kind = 1,
          tag = 1,
          hotPoint = 1,
          playerCount = 1,
          playingCount = 1,
          recommendReason = 0,
          trend = 1,
          wire = 0
        }
      }
    }
  },
  secondTabs = {
    list = {
      {
        id = 2,
        name = "\230\142\168\232\141\144$191",
        type = 1,
        pageCount = 36,
        cardId = 3,
        RptCardID = "LABEL_CONTAINER",
        a_tips = "\229\136\134\231\177\187-\230\142\168\232\141\144",
        spreadCfg = {
          groupId = 0,
          startIdx = 1,
          istSeq = 0,
          pageCap = 20,
          pageAdLmt = 1
        },
        thirdTabs = {
          {
            RptCompID = "OtherTab",
            RptCardID = "OTHER_CONTENT",
            name = "\229\133\182\228\187\150$4708",
            urlParams = {
              "game_label=8"
            }
          }
        }
      }
    }
  },
  ABKeys = {
    fullSwitch = true,
    level1Keys = {},
    level2Keys = {},
    level3Keys = {}
  },
  topicCards = {
    list = {
      {
        id = 1000,
        useState = {
          name = 1,
          mapCount = 1,
          downCount = 1,
          playCount = 1
        }
      }
    }
  },
  SelectedMapsSecondTabs = {
    list = {
      {
        id = 2000,
        name = "\229\156\176\229\155\190$6030",
        type = 3,
        pageCount = 20,
        bannerGroupId = 0,
        cardId = 4,
        RptCardID = "RECOMMENDATION_MAP",
        a_tips = "\229\188\128\229\143\145\230\181\139\232\175\149\231\148\168\231\178\190\233\128\137",
        isFirstRefreshSeq = 86400,
        spreadCfg = {
          groupId = 0,
          startIdx = 1,
          istSeq = 0,
          pageCap = 20,
          pageAdLmt = 1
        },
        thirdTabs = {
          {
            name = "\231\187\188\229\144\136$427",
            b_tips = "\231\187\188\229\144\136",
            ingorRmdValue = true,
            ingorSltValue = false,
            urlParams = {
              new_count = 5,
              opreator_count = 0,
              old_count = 20
            },
            customInsertCfgId = 1,
            RptCardID = "RECOMMENDATION_MAP"
          }
        }
      }
    }
  },
  selectMaps = {
    configs = {
      {
        tips = "\231\178\190\233\128\137-\229\156\176\229\155\190 \228\186\186\229\183\165\233\133\141\231\189\174",
        id = 1,
        insertPos = 1,
        insertCnt = 3,
        list = {0}
      }
    }
  },
  TopicSecondTabs = {
    list = {
      {
        id = 3000,
        name = "\232\175\157\233\162\152$25239",
        type = 4,
        pageCount = 1,
        cardId = 1000,
        RptCardID = "RECOMMENDATION_TOPIC",
        thirdTabs = {
          {
            type = 1,
            name = "\231\187\188\229\144\136$427",
            funcSwitch = true,
            urlParams = {order = 9},
            RptCompID = "AllTab",
            RptCardID = "ALL_TOPIC",
            topicIds = {}
          },
          {
            type = 2,
            name = "\230\142\146\232\161\140$25241",
            funcSwitch = true,
            urlParams = {order = 1},
            RptCompID = "RankTab",
            RptCardID = "RANK_TOPIC"
          },
          {
            type = 3,
            name = "\230\136\145\231\154\132$25243",
            RptCompID = "MyTab",
            RptCardID = "MY_TOPIC",
            funcSwitch = true
          }
        }
      }
    }
  },
  secondRankTabs = {
    list = {
      {
        id = 1000,
        type = 2,
        pageCount = 20,
        cardId = 2,
        thirdTabs = {
          {
            RptCardID = "HOTTEST_BOARD",
            name = "\231\187\188\229\144\136$427",
            urlParams = {
              "rank_type=0",
              "game_label=1"
            },
            b_tips = "\228\187\133\230\156\137\228\184\128\228\184\1703\231\186\167 \228\188\154\233\154\144\232\151\143"
          }
        },
        name = "\230\156\128\232\191\145\231\131\173\233\151\168$191",
        RptCardID = "HOTTEST_BOARD",
        a_tips = "\230\142\146\232\161\140\230\166\156-\231\131\173\233\151\168"
      },
      {
        id = 1001,
        name = "\229\136\134\231\177\187$1052",
        type = 2,
        pageCount = 20,
        cardId = 2,
        RptCardID = "LABEL_BOARD_CONTAINER",
        thirdTabs = {
          {
            RptCompID = "AdvetureTab",
            RptCardID = "BOARD_ADVENTURE_CONTENT",
            name = "\229\134\146\233\153\169$4702",
            urlParams = {
              "rank_type=0",
              "game_label=2"
            }
          },
          {
            RptCompID = "CreatTab",
            RptCardID = "BOARD_CREAT_CONTENT",
            name = "\229\136\155\233\128\160$4703",
            urlParams = {
              "rank_type=0",
              "game_label=3"
            }
          },
          {
            RptCompID = "CombatTab",
            RptCardID = "BOARD_COMBAT_CONTENT",
            name = "\229\175\185\230\136\152$4704",
            urlParams = {
              "rank_type=0",
              "game_label=4"
            }
          },
          {
            RptCompID = "ElectricTab",
            RptCardID = "BOARD_ELETRIC_CONTENT",
            name = "\231\148\181\232\183\175$4705",
            urlParams = {
              "rank_type=0",
              "game_label=5"
            }
          },
          {
            RptCompID = "DycrptTab",
            RptCardID = "BOARD_DECRPT_CONTENT",
            name = "\232\167\163\229\175\134$4706",
            urlParams = {
              "rank_type=0",
              "game_label=6"
            }
          },
          {
            RptCompID = "ParkourTab",
            RptCardID = "BOARD_PARKOUR_CONTENT",
            name = "\232\183\145\233\133\183$4707",
            urlParams = {
              "rank_type=0",
              "game_label=7"
            }
          },
          {
            RptCompID = "OtherTab",
            RptCardID = "BOARD_OTHER_CONTENT",
            name = "\229\133\182\228\187\150$4708",
            urlParams = {
              "rank_type=0",
              "game_label=8"
            }
          }
        }
      }
    }
  },
  dispatchRoomSecondTabs = {
    list = {
      {
        id = 5000,
        name = "\230\136\191\233\151\180[hide]",
        type = 6,
        pageCount = 20,
        cardId = 1,
        RptCardID = "GAME_ADVENTURE_CREATE",
        thirdTabs = {
          {
            RptCardID = "GAME_ADVENTURE_CREATE",
            name = "\230\136\191\233\151\180",
            pullUpRefresh = true,
            customInsertCfgId = 1
          }
        }
      }
    }
  },
  roomCards = {
    list = {
      {
        id = 0,
        useState = {
          mapName = 1,
          hostName = 1,
          hostHead = 1,
          rentTag = 1,
          mapPic = 1,
          roomName = 1,
          playerNum = 1,
          pwdTag = 1
        }
      }
    }
  },
  littleGameMapTab = {
    list = {
      {
        id = 7000,
        name = "\229\133\168\233\131\168[hide]",
        type = 7,
        pageCount = 20,
        cardId = 1,
        RptCardID = "GAME_SMALL_GAME",
        thirdTabs = {
          {
            RptCardID = "GAME_SMALL_GAME",
            name = "\229\133\168\233\131\168$28802",
            urlParams = {
              "act=get_casual_map_list"
            },
            customInsertCfgId = 0
          }
        }
      }
    }
  }
}
_G.GameHallDefaultCfg = GameHallDefaultCfg
