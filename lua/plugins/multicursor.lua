-- multicursor.nvim: VSCode-style multi-cursor editing
return {{
    "jake-stewart/multicursor.nvim",
    branch = "1.0", -- Stable branch (upstream has no version tags)
    keys = {{
        "<C-d>", -- Add next occurrence of word/selection (VSCode)
        function()
            require("multicursor-nvim").matchAddCursor(1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor to next match"
    }, {
        "<C-S-l>", -- Select all occurrences (VSCode)
        function()
            require("multicursor-nvim").matchAllAddCursors()
        end,
        mode = {"n", "x"},
        desc = "Add cursor to all matches"
    }, {
        "<C-A-Up>", -- Add cursor above (VSCode)
        function()
            require("multicursor-nvim").lineAddCursor(-1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor above"
    }, {
        "<C-A-Down>", -- Add cursor below (VSCode)
        function()
            require("multicursor-nvim").lineAddCursor(1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor below"
    }, {
        "<A-LeftMouse>", -- Add/remove cursor (VSCode)
        function()
            require("multicursor-nvim").handleMouse()
        end,
        mode = "n",
        desc = "Add or remove cursor"
    }, {
        "<A-LeftDrag>",
        function()
            require("multicursor-nvim").handleMouseDrag()
        end,
        mode = "n",
        desc = "Add cursors by dragging"
    }, {
        "<A-LeftRelease>",
        function()
            require("multicursor-nvim").handleMouseRelease()
        end,
        mode = "n",
        desc = "Finish adding cursors"
    }, {
        -- Fallback for terminals that don't forward Alt+Click
        "<C-LeftMouse>",
        function()
            require("multicursor-nvim").handleMouse()
        end,
        mode = "n",
        desc = "Add or remove cursor"
    }, {
        -- Leader fallbacks for terminals that can't send shifted/ctrl-alt chords
        "<leader>mn",
        function()
            require("multicursor-nvim").matchAddCursor(1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor to next match"
    }, {
        "<leader>mN",
        function()
            require("multicursor-nvim").matchAddCursor(-1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor to previous match"
    }, {
        "<leader>mA",
        function()
            require("multicursor-nvim").matchAllAddCursors()
        end,
        mode = {"n", "x"},
        desc = "Add cursor to all matches"
    }, {
        "<leader>m<Up>",
        function()
            require("multicursor-nvim").lineAddCursor(-1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor above"
    }, {
        "<leader>m<Down>",
        function()
            require("multicursor-nvim").lineAddCursor(1)
        end,
        mode = {"n", "x"},
        desc = "Add cursor below"
    }},
    config = function()
        local mc = require("multicursor-nvim")
        mc.setup()

        -- Mappings active only while multiple cursors exist
        mc.addKeymapLayer(function(layerSet)
            -- Esc clears all cursors, or re-enables them if they were locked
            layerSet("n", "<Esc>", function()
                if mc.cursorsEnabled() then
                    mc.clearCursors()
                else
                    mc.enableCursors()
                end
            end)

            -- Remove the current cursor
            layerSet({"n", "x"}, "<leader>mx", mc.deleteCursor)
        end)
    end
}}
