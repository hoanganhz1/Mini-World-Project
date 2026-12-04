FlyoutTopBlockList = {
  {
    type = "control_if",
    id = 1,
    messages = {
      {
        msg = "\229\166\130\230\158\156 %1",
        args = {
          {
            type = "input_value",
            name = "CONDITION",
            check = VCValueType.Boolean
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = "SUBSTACK"
          }
        }
      }
    }
  },
  {
    type = "control_ifelse",
    messages = {
      {
        msg = "\229\166\130\230\158\156 %1",
        args = {
          {
            type = "input_value",
            name = "CONDITION",
            check = VCValueType.Boolean
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = "SUBSTACK"
          }
        }
      },
      {msg = "\229\144\166\229\136\153"},
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = "SUBSTACK"
          }
        }
      }
    }
  },
  {
    type = "control_repeat",
    id = 3487845,
    messages = {
      {
        msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
        args = {
          {
            type = "input_value",
            name = "CONDITION",
            check = VCValueType.Boolean,
            value = 10,
            min = 0
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = "SUBSTACK"
          }
        }
      }
    }
  },
  {
    type = "math_equal",
    id = 2,
    output = VCValueType.Boolean,
    messages = {
      {
        msg = "%1 == %2",
        args = {
          {
            type = "input_value",
            name = "A",
            check = VCValueType.Number,
            value = 0
          },
          {
            type = "input_value",
            name = "B",
            check = VCValueType.Number,
            value = 0
          }
        }
      }
    }
  },
  {
    type = "test_action_SetDayTime",
    id = 3000,
    messages = {
      {
        msg = "\232\174\190\231\189\174\230\151\182\233\151\180 = %1",
        args = {
          {
            type = "input_value",
            name = "X",
            check = VCValueType.Number,
            value = 0
          }
        }
      }
    }
  },
  {
    type = "test_event_GameStart",
    name = "EVENT",
    preStatement = "Null",
    nextStatement = "Input",
    messages = {
      {
        msg = "\229\189\147\230\184\184\230\136\143\229\144\175\229\138\168\230\151\182"
      }
    }
  },
  {
    type = "EventClickBlock",
    name = "EVENT",
    eventName = "Player.ClickBlock",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\229\189\147\228\187\187\230\132\143\231\142\169\229\174\182\231\130\185\229\135\187\230\150\185\229\157\151"
      }
    }
  },
  {
    type = "EventPlayAction",
    name = "EVENT",
    eventName = "Player.PlayAction",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\228\187\187\230\132\143\231\142\169\229\174\182\228\189\191\231\148\168\232\161\168\230\131\133"
      }
    }
  },
  {
    type = "EventMoveOneBlockSize",
    name = "EVENT",
    eventName = "Player.MoveOneBlockSize",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\167\187\229\138\168\228\184\128\230\160\188"
      }
    }
  },
  {
    type = "math_add",
    id = 454,
    output = VCValueType.Number,
    messages = {
      {
        msg = "%1 + %2",
        args = {
          {
            type = "input_value",
            name = "A",
            check = VCValueType.Number,
            value = 0
          },
          {
            type = "input_value",
            name = "B",
            check = VCValueType.Number,
            value = 0
          }
        }
      }
    }
  },
  {
    type = "math_sub",
    id = 167,
    output = VCValueType.Number,
    messages = {
      {
        msg = "%1 - %2",
        args = {
          {
            type = "input_value",
            name = "A",
            check = VCValueType.Number,
            value = 0
          },
          {
            type = "input_value",
            name = "B",
            check = VCValueType.Number,
            value = 0
          }
        }
      }
    }
  },
  {
    type = "action_sendChat",
    name = "ACTION",
    preStatement = VSStatementType.Input,
    nextStatement = VSStatementType.Input,
    messages = {
      {
        msg = "\229\143\145\233\128\129\232\129\138\229\164\169\230\182\136\230\129\175 %1",
        args = {
          {
            type = "input_value",
            name = "CHAT",
            check = VCValueType.String,
            value = "hello"
          }
        }
      }
    }
  },
  {
    type = "ActonSetHours",
    name = "ACTION",
    actionName = "World:setHours",
    blockType = VSBlockType.Action,
    messages = {
      {
        msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
        args = {
          {
            type = "input_value",
            name = "X",
            check = VCValueType.Number,
            value = 0
          }
        }
      }
    }
  },
  {
    type = "ActionSendSystemMsg",
    name = "ACTION",
    actionName = "Chat:sendSystemMsg",
    blockType = VSBlockType.Action,
    messages = {
      {
        msg = "\229\143\145\233\128\129\232\129\138\229\164\169\228\191\161\230\129\175: %1",
        args = {
          {
            type = "input_value",
            name = "MSG",
            check = VCValueType.String,
            value = "hello world"
          }
        }
      }
    }
  }
}
FlyoutTopBlockList111 = {
  {
    type = "control_if",
    id = 1,
    messages = {
      {
        msg = "\229\166\130\230\158\156 %1",
        args = {
          {
            type = "input_value",
            name = "CONDITION",
            check = VCValueType.Boolean
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = "SUBSTACK"
          }
        }
      }
    }
  }
}
MainTopBlockList222 = {
  {
    type = "test_event_GameStart",
    id = 1100,
    name = "EVENT",
    preStatement = VSStatementType.Null,
    nextStatement = VSStatementType.Input,
    blockType = "xxx",
    messages = {
      {
        msg = "\229\189\147\230\184\184\230\136\143\229\144\175\229\138\168\230\151\182"
      }
    },
    nextBlock = {
      type = "control_if",
      messages = {
        {
          msg = "\229\166\130\230\158\156 %1",
          args = {
            {
              type = "input_value",
              name = "CONDITION",
              check = VCValueType.Boolean,
              innerBlock = {
                type = "math_equal",
                id = 15454564,
                output = VCValueType.Boolean,
                messages = {
                  {
                    msg = "%1 == %2",
                    args = {
                      {
                        type = "input_value",
                        name = "A",
                        check = VCValueType.Number,
                        value = 0,
                        innerBlock = {
                          type = "math_add",
                          id = 454,
                          output = VCValueType.Number,
                          messages = {
                            {
                              msg = "%1 + %2",
                              args = {
                                {
                                  type = "input_value",
                                  name = "A",
                                  check = VCValueType.Number,
                                  value = 0
                                },
                                {
                                  type = "input_value",
                                  name = "B",
                                  check = VCValueType.Number,
                                  value = 0
                                }
                              }
                            }
                          }
                        }
                      },
                      {
                        type = "input_value",
                        name = "B",
                        check = VCValueType.Number,
                        value = 0,
                        innerBlock = {
                          type = "math_sub",
                          id = 167,
                          output = VCValueType.Number,
                          messages = {
                            {
                              msg = "%1 - %2",
                              args = {
                                {
                                  type = "input_value",
                                  name = "A",
                                  check = VCValueType.Number,
                                  value = 0
                                },
                                {
                                  type = "input_value",
                                  name = "B",
                                  check = VCValueType.Number,
                                  value = 0
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = "SUBSTACK",
              nextBlock = {
                type = "test_action_SetDayTime",
                id = 45456454,
                messages = {
                  {
                    msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
                    args = {
                      {
                        type = "input_value",
                        name = "X",
                        check = VCValueType.Number,
                        value = 1
                      }
                    }
                  }
                }
              }
            }
          }
        }
      },
      nextBlock = {
        type = "control_repeat",
        messages = {
          {
            msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
            args = {
              {
                type = "input_value",
                name = "CONDITION",
                check = VCValueType.Boolean,
                value = 10,
                min = 0
              }
            }
          },
          {
            msg = "%1",
            args = {
              {
                type = VCInputType.InputStatement,
                name = "SUBSTACK",
                nextBlock = {
                  type = "test_action_SetDayTime",
                  messages = {
                    {
                      msg = "time = %1",
                      args = {
                        {
                          type = "input_value",
                          name = "X",
                          check = VCValueType.Number,
                          value = 0
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        },
        nextBlock = {
          type = "control_if",
          messages = {
            {
              msg = "\229\166\130\230\158\156 %1",
              args = {
                {
                  type = "input_value",
                  name = "CONDITION",
                  check = VCValueType.Boolean,
                  value = "false"
                }
              }
            },
            {
              msg = "%1",
              args = {
                {
                  type = VCInputType.InputStatement,
                  name = "SUBSTACK"
                }
              }
            }
          }
        }
      }
    }
  },
  {
    type = "test_event_GameStart",
    name = "EVENT",
    messages = {
      {
        msg = "\229\189\147\230\184\184\230\136\143\229\144\175\229\138\168\230\151\182"
      }
    },
    nextBlock = {
      type = "control_if",
      messages = {
        {
          msg = "\229\166\130\230\158\156 %1",
          args = {
            {
              type = "input_value",
              name = "CONDITION",
              check = VCValueType.Boolean,
              value = "true"
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = VCInputType.InputStatement,
              name = "SUBSTACK",
              nextBlock = {
                type = "action_sendChat",
                name = "ACTION",
                preStatement = VSStatementType.Input,
                nextStatement = VSStatementType.Input,
                messages = {
                  {
                    msg = "\229\143\145\233\128\129\232\129\138\229\164\169\230\182\136\230\129\175 %1 \229\146\140 %2",
                    args = {
                      {
                        type = "input_value",
                        name = "CHAT",
                        check = VCValueType.String,
                        value = "hello"
                      },
                      {
                        type = "input_value",
                        name = "CHAT",
                        check = VCValueType.String,
                        value = "world"
                      }
                    }
                  },
                  {
                    msg = "\231\187\153\231\142\169\229\174\182 %1",
                    args = {
                      {
                        type = "input_value",
                        name = "CHAT",
                        check = VCValueType.Number,
                        value = "1112450329"
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
MainTopBlockList333 = {
  {
    type = "SetPlayerPosition",
    name = VCBlockName.Action,
    messages = {
      {
        msg = "\232\174\190\231\189\174\231\142\169\229\174\182\228\189\141\231\189\174%1",
        args = {
          {
            type = VCInputType.InputVec3,
            name = "POSITION",
            check = VCValueType.Vector3,
            value = {
              0,
              0,
              0
            },
            messages = {
              {
                msg = "X%1 Y%2 Z%3",
                args = {
                  {
                    type = VCInputType.InputValue,
                    name = "X",
                    check = VCValueType.Number,
                    value = 0
                  },
                  {
                    type = VCInputType.InputValue,
                    name = "Y",
                    check = VCValueType.Number,
                    value = 0
                  },
                  {
                    type = VCInputType.InputValue,
                    name = "Z",
                    check = VCValueType.Number,
                    value = 0
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
MainTopBlockList444 = {
  {
    type = VCSpecialType.TriggerBlock,
    blockType = VSBlockType.TriggerBlock,
    children = {
      event = {
        {
          activate = true,
          block = {
            type = "EventClickBlock",
            name = VCBlockName.Event,
            eventName = "Player.ClickBlock",
            preStatement = VSStatementType.Null,
            nextStatement = VSStatementType.Input,
            messages = {
              {
                msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\130\185\229\135\187\230\150\185\229\157\151"
              }
            }
          }
        },
        {
          activate = true,
          block = {
            type = "EventMoveOneBlockSize",
            name = VCBlockName.Event,
            eventName = "Player.MoveOneBlockSize",
            preStatement = VSStatementType.Null,
            nextStatement = VSStatementType.Input,
            messages = {
              {
                msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\167\187\229\138\168\228\184\128\230\160\188"
              }
            }
          }
        }
      },
      condition = {
        {
          activate = true,
          block = {
            type = "math_equal",
            output = VCValueType.Boolean,
            messages = {
              {
                msg = "%1 == %2",
                args = {
                  {
                    type = VCInputType.InputValue,
                    inherit = VCSpecialType.InputNumber
                  },
                  {
                    type = VCInputType.InputValue,
                    inherit = VCSpecialType.InputNumber
                  }
                }
              }
            }
          }
        },
        {
          activate = true,
          block = {
            type = "math_equal",
            output = VCValueType.Boolean,
            messages = {
              {
                msg = "%1 == %2",
                args = {
                  {
                    type = VCInputType.InputValue,
                    inherit = VCSpecialType.InputNumber
                  },
                  {
                    type = VCInputType.InputValue,
                    inherit = VCSpecialType.InputNumber
                  }
                }
              }
            }
          }
        }
      },
      action = {
        {
          activate = true,
          block = {
            type = "ActonSetHours",
            name = VCBlockName.Action,
            actionName = "World:setHours",
            messages = {
              {
                msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
                args = {
                  {
                    type = VCInputType.InputValue,
                    name = "HOUR",
                    check = VCValueType.Number,
                    value = 7
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
MainTopBlockList555 = {
  {
    type = "control_repeat",
    messages = {
      {
        msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
        args = {
          {
            type = VCInputType.InputValue,
            name = VCBlockName.Condition,
            check = VCValueType.Number,
            value = 3,
            min = 0
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = VCBlockName.Substack
          }
        }
      }
    }
  },
  {
    type = "repeat_forever",
    messages = {
      {
        msg = "\233\135\141\229\164\141\230\137\167\232\161\140"
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = VCBlockName.Substack
          }
        }
      }
    }
  },
  {
    type = "repeat_until",
    messages = {
      {
        msg = "\233\135\141\229\164\141\230\137\167\232\161\140\231\155\180\229\136\176 %1",
        args = {
          {
            type = VCInputType.InputBoolean,
            name = VCBlockName.Condition,
            check = VCValueType.Boolean,
            value = "false"
          }
        }
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = VCBlockName.Substack
          }
        }
      }
    }
  }
}
MainTopBlockList = {
  {
    type = "EventClickBlock",
    name = "EVENT",
    eventName = "Player.ClickBlock",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\130\185\229\135\187\230\150\185\229\157\151"
      }
    },
    nextBlock = {
      type = "control_ifelse",
      blockType = VSBlockType.ConditionElse,
      messages = {
        {
          msg = "\229\166\130\230\158\156 %1",
          args = {
            {
              type = "input_value",
              name = "CONDITION",
              check = "Boolean",
              innerBlock = {
                type = "math_equal",
                output = "Boolean",
                blockType = VSBlockType.Boolean,
                messages = {
                  {
                    msg = "%1 == %2",
                    args = {
                      {
                        type = "input_value",
                        name = "A",
                        check = "Number",
                        value = 0,
                        innerBlock = {
                          type = "math_add",
                          output = "Number",
                          blockType = VSBlockType.Variable,
                          messages = {
                            {
                              msg = "%1 + %2",
                              args = {
                                {
                                  type = "input_value",
                                  name = "A",
                                  check = "Number",
                                  value = 0
                                },
                                {
                                  type = "input_value",
                                  name = "B",
                                  check = "Number",
                                  value = 0
                                }
                              }
                            }
                          }
                        }
                      },
                      {
                        type = "input_value",
                        name = "B",
                        check = "Number",
                        value = 0,
                        innerBlock = {
                          type = "math_sub",
                          output = "Number",
                          blockType = VSBlockType.Variable,
                          messages = {
                            {
                              msg = "%1 - %2",
                              args = {
                                {
                                  type = "input_value",
                                  name = "A",
                                  check = "Number",
                                  value = 0
                                },
                                {
                                  type = "input_value",
                                  name = "B",
                                  check = "Number",
                                  value = 0
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        },
        {
          msg = "%1",
          args = {
            {
              type = "input_statement",
              name = "SUBSTACK",
              nextBlock = {
                type = "ActonSetHours",
                name = "ACTION",
                actionName = "World:setHours",
                blockType = VSBlockType.Action,
                messages = {
                  {
                    msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
                    args = {
                      {
                        type = "input_value",
                        name = "HOUR",
                        check = VCValueType.Number,
                        value = 0
                      }
                    }
                  }
                }
              }
            }
          }
        },
        {msg = "\229\144\166\229\136\153"},
        {
          msg = "%1",
          args = {
            {
              type = "input_statement",
              name = "SUBSTACK",
              nextBlock = {
                type = "control_repeat",
                blockType = VSBlockType.Condition,
                messages = {
                  {
                    msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
                    args = {
                      {
                        type = "input_value",
                        name = "CONDITION",
                        check = "Boolean",
                        value = 10,
                        min = 0
                      }
                    }
                  },
                  {
                    msg = "%1",
                    args = {
                      {
                        type = "input_statement",
                        name = "SUBSTACK",
                        nextBlock = {
                          type = "ActionSendSystemMsg",
                          blockType = VSBlockType.Action,
                          name = "ACTION",
                          actionName = "Chat:sendSystemMsg",
                          messages = {
                            {
                              msg = "\229\143\145\233\128\129\232\129\138\229\164\169\228\191\161\230\129\175: %1",
                              args = {
                                {
                                  type = "input_value",
                                  name = "MSG",
                                  check = VCValueType.String,
                                  value = "hello world"
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      },
      nextBlock = {
        type = "control_repeat",
        blockType = VSBlockType.Condition,
        messages = {
          {
            msg = "\233\135\141\229\164\141\230\137\167\232\161\140 %1 \230\172\161",
            args = {
              {
                type = "input_value",
                name = "CONDITION",
                check = "Boolean",
                value = 10,
                min = 0
              }
            }
          },
          {
            msg = "%1",
            args = {
              {
                type = "input_statement",
                name = "SUBSTACK",
                nextBlock = {
                  type = "ActionSendSystemMsg",
                  blockType = VSBlockType.Action,
                  name = "ACTION",
                  actionName = "Chat:sendSystemMsg",
                  messages = {
                    {
                      msg = "\229\143\145\233\128\129\232\129\138\229\164\169\228\191\161\230\129\175: %1",
                      args = {
                        {
                          type = "input_value",
                          name = "MSG",
                          check = VCValueType.String,
                          value = "\228\189\160\229\165\189"
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  },
  {
    type = "EventMoveOneBlockSize",
    name = "EVENT",
    eventName = "Player.MoveOneBlockSize",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\167\187\229\138\168\228\184\128\230\160\188"
      }
    },
    nextBlock = {
      type = "ActonSetHours",
      name = "ACTION",
      actionName = "World:setHours",
      blockType = VSBlockType.Action,
      messages = {
        {
          msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
          args = {
            {
              type = "input_value",
              name = "HOUR",
              check = VCValueType.Number,
              value = 7
            }
          }
        }
      }
    }
  }
}
