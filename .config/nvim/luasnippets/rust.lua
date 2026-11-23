-- Bevy 0.20 + BSN snippets, modelled on thenomadlad/bevy-familiar.
-- Lists (enum variants, fields, actions) end in an empty choice: <C-j> adds one more entry, <Tab> moves on.
local ls = require "luasnip"
local s, sn, t, i, c, d = ls.snippet, ls.snippet_node, ls.text_node, ls.insert_node, ls.choice_node, ls.dynamic_node
local rep = require("luasnip.extras").rep
local fmt = require("luasnip.extras.fmt").fmt
local fmta = require("luasnip.extras.fmt").fmta

local function snake(name) return (name:gsub("(%l)(%u)", "%1_%2"):lower()) end

-- dynamic-node function for a growable list; entry() returns fresh nodes and the next free jump index
local function more(entry)
  local function rec()
    local nodes, next = entry()
    table.insert(nodes, d(next, rec))
    return sn(nil, c(1, { t "", sn(nil, nodes) }))
  end
  return rec
end

local variant = more(function() return { t { "", "    " }, i(1, "Variant"), t "," }, 2 end)
local field = more(function() return { t { "", "    " }, i(1, "field"), t ": ", i(2, "f32"), t "," }, 3 end)
local action = more(function()
  return { t { "", "", "#[derive(InputAction)]", "#[action_output(" }, i(2, "bool"), t { ")]", "struct " }, i(1, "Action"), t ";" }, 3
end)

return {
  s({ trig = "bplugin", name = "module plugin fn" }, fmta([[
    pub(super) fn plugin(app: &mut App) {
        app.<>;
    }
  ]], { i(1, "add_systems(Update, system.in_set(GameplaySet))") })),

  s({ trig = "bstate", name = "States enum" }, fmta([[
    #[derive(Debug, Clone, Copy, Default, Eq, PartialEq, Hash, States)]
    enum <name> {
        #[default]
        <first>,<rest>
    }
  ]], { name = i(1, "AppState"), first = i(2, "MainMenu"), rest = d(3, variant) })),

  s({ trig = "bsubstate", name = "SubStates enum" }, fmta([[
    #[derive(Debug, Clone, Copy, Default, Eq, PartialEq, Hash, SubStates)]
    #[source(<source>)]
    enum <name> {
        #[default]
        <first>,<rest>
    }
  ]], { name = i(1, "GameState"), source = i(2, "AppState = AppState::InGame"), first = i(3, "Running"), rest = d(4, variant) })),

  s({ trig = "bcomp", name = "Component struct" }, fmta([[
    #[derive(Component, Default, Clone, Debug)]
    pub(super) struct <name> {<fields>
    }
  ]], { name = i(1, "Name"), fields = d(2, field) })),

  s({ trig = "bacts", name = "InputAction structs" }, fmta([[
    #[derive(InputAction)]
    #[action_output(<out>)]
    struct <name>;<rest>
  ]], { name = i(1, "Action"), out = i(2, "bool"), rest = d(3, action) })),

  -- the hud.rs toggle observer; fn name defaults to toggle_<action minus "Toggle">
  s({ trig = "btoggle", name = "state toggle observer" }, fmt([[
    fn [fname](
        _: On<Start<[action]>>,
        current_state: Res<State<[state]>>,
        mut next_state: ResMut<NextState<[s2]>>,
    ) {
        next_state.set_if_different(match current_state.get() {
            [s3]::[variant] => [s4]::[back],
            _ => [s5]::[v2],
        });
    }
  ]], {
    action = i(1, "ItemsMenuToggle"),
    state = i(2, "GameState"),
    variant = i(3, "Items"),
    back = i(4, "Running"),
    fname = d(5, function(args)
      local base = snake(args[1][1]):gsub("_toggle$", "")
      return sn(nil, i(1, "toggle_" .. base))
    end, { 1 }),
    s2 = rep(2), s3 = rep(2), s4 = rep(2), s5 = rep(2), v2 = rep(3),
  }, { delimiters = "[]" })),

  s({ trig = "bscene", name = "SceneComponent + scene()" }, fmta([[
    #[derive(SceneComponent, Default, Clone, Debug)]
    pub(super) struct <name>;

    impl <name2> {
        fn scene() ->> impl Scene {
            bsn! {
                <body>
            }
        }
    }
  ]], { name = i(1, "Name"), name2 = rep(1), body = i(0) })),

  s({ trig = "btimer", name = "Timer resource" }, fmta([[
    #[derive(Resource, Clone, Debug)]
    struct <name> {
        timer: Timer,
    }

    impl Default for <name2> {
        fn default() ->> Self {
            <name3> {
                timer: Timer::from_seconds(<secs>, TimerMode::<mode>),
            }
        }
    }
  ]], {
    name = i(1, "SpawnHandler"),
    name2 = rep(1),
    name3 = rep(1),
    secs = i(2, "5.0"),
    mode = c(3, { t "Repeating", t "Once" }),
  })),
}
