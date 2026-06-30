-- Debug Adapter Protocol setup for Rust/Tauri debugging via codelldb.
--
-- Layers, in order of "distance from the actual debugger":
--   nvim-dap       -> the DAP client. Speaks the protocol, nothing more.
--   codelldb       -> the adapter binary. Translates DAP <-> LLDB for Rust.
--                     (downloaded separately, NOT a Lua plugin, see TODO below)
--   nvim-dap-ui    -> visual cockpit: breakpoints/stack/variables panes
--   nvim-nio       -> async lib nvim-dap-ui depends on
--   overseer.nvim  -> runs background tasks (e.g. `trunk serve`, `tauri dev`)
--                     that the debugger then attaches to

return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
		},
		keys = {
			{
				"<F5>",
				function()
					require("dap").continue()
				end,
				desc = "Debug: Continue",
			},
			{
				"<F6>",
				function()
					require("dap").disconnect({ terminateDebuggee = true })
				end,
				desc = "Debug: Disconnect",
			},
			{
				"<F10>",
				function()
					require("dap").step_over()
				end,
				desc = "Debug: Step Over",
			},
			{
				"<F11>",
				function()
					require("dap").step_into()
				end,
				desc = "Debug: Step Into",
			},
			{
				"<F12>",
				function()
					require("dap").step_out()
				end,
				desc = "Debug: Step Out",
			},
			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "Debug: Toggle Breakpoint",
			},
		},
		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dap.adapters.codelldb = {
				type = "server",
				port = "${port}",
				executable = {
					command = "/home/khewa/.local/share/codelldb/extension/adapter/codelldb",
					args = { "--port", "${port}" },
				},
			}

			dap.configurations.rust = {
				{
					name = "Launch file",
					type = "codelldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
					end,
					cwd = "${workspaceFolder}",
					stopOnEntry = false,
				},
			}

			dapui.setup()

			-- Auto-open/close the dapui panes around session lifecycle events
			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.launch.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end
			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end

			vim.fn.sign_define("DapBreakpoint", { text = "🟥", texthl = "", linehl = "", numhl = "" })
			vim.fn.sign_define("DapStopped", { text = "▶️", texthl = "", linehl = "", numhl = "" })
		end,
	},
	{
		"stevearc/overseer.nvim",
		opts = {},
		keys = {
			{
				"<leader>do",
				function()
					require("overseer").toggle()
				end,
				desc = "Overseer: Toggle",
			},
			{
				"<leader>dR",
				function()
					require("overseer").run_template()
				end,
				desc = "Overseer: Run Template",
			},
		},
	},
}
