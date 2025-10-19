-- Create Vault Resource Monitor 1.0
-- by Jitsuki
-- Github: jitsuki

local screens = {
	main = "monitor_3" -- Change to your main monitor
};
local vaults = {};
local current_txt_line = 1;

function main()
	 for index, vault in pairs(vaults) do
	 	local percentage = get_remaining_cap(vault);

	 	write_text_line(index, percentage);
	 end
end

function write_text_line(index, percentage)
	local monitor = peripheral.wrap(screens.main);
	local output_text = string.format("Vault %d: %.2f%%", index, percentage);

	if current_txt_line == 1 then
		-- Renders header
		monitor.clear();
		monitor.setCursorPos(1, 1);
		monitor.write("CAP. REST.");
	    current_txt_line = 2;
	end

	monitor.setTextScale(1);
	monitor.setCursorPos(1, current_txt_line);
	monitor.write(output_text);

	current_txt_line = current_txt_line + 1;
end

function get_remaining_cap(vault_name)
	local vault = peripheral.wrap(vault_name);
	local vault_content = vault.list();
	local vault_blocks = 81; -- This is the max vault size of createmod
	local vault_size = vault_blocks * 1280; -- Each vault block has 20 stacks of itens (20 * 64)
	local vault_items_qtd = 0;

	for slot, info in pairs(vault_content) do
		vault_items_qtd = vault_items_qtd + (info.count or 0);
	end

	local percentageUsed = (vault_items_qtd * 100) / vault_size;

	return 100 -percentageUsed;
end

function pre_config()
	-- Search all vaults on network and
	-- add on global vaults array
	local allPeripherals = peripheral.getNames();

	for _, name in ipairs(allPeripherals) do
	  local type = peripheral.getType(name);
	  local prefix = "create:item_vault";
	  local peripheralName = string.sub(name, 1, #prefix);
	  local isVault = peripheralName == "create:item_vault";

	  if isVault then
	    table.insert(vaults, name);

	    print("Vault found.");
	    print(name);
	  end
	end
end

function run()
	pre_config();
	
	while true do
		current_txt_line = 1;

	    main()
	    os.sleep(5) -- Refresh every 5s
	  end
end

run();
