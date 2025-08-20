//!
//!

const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");

/// `rl.getColor` only accepts a `u32`. Performing `@intCast` on the return value
/// of `rg.getStyle` invokes checked undefined behavior from Zig when passed to
/// `rl.getColor`, hence the custom implementation here...
fn getColor(hex: i32) rl.Color {
    var color: rl.Color = .black;
    // zig fmt: off
    color.r = @intCast((hex >> 24) & 0xFF);
    color.g = @intCast((hex >> 16) & 0xFF);
    color.b = @intCast((hex >>  8) & 0xFF);
    color.a = @intCast((hex >>  0) & 0xFF);
    // zig fmt: on
    return color;
}

// Additions while converting from c->zig
const NULLSTRING = ""; // can't pass null for non-optional pointers, so use this whenever that was done

//------------------------------------------------------------------------------------
// Program main entry point
//------------------------------------------------------------------------------------
pub fn main() !void {

    // Initialization
    //---------------------------------------------------------------------------------------
    const screenWidth = 960;
    const screenHeight = 560;

    rl.initWindow(screenWidth, screenHeight, "raygui - controls test suite");
    defer rl.closeWindow();

    rl.setExitKey(.null);

    // GUI controls initialization
    //----------------------------------------------------------------------------------

    var dropdownBox000Active: u32 = 0;
    var dropDown000EditMode: bool = false;

    var dropDownBox001Active: u32 = 0;
    var dropDown001EditMode: bool = false;

    var spinner001Value: i32 = 0;
    var spinnerEditMode: bool = false;

    var valueBox002Value: i32 = 0;
    var valueBoxEditMode: bool = false;

    var textBoxText: [64]u8 = [_]u8{"Text box"};
    var textBoxEditMode: bool = false;

    const textBoxMultiText =
        \\Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
        \\
        \\Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.
        \\
        \\Thisisastringlongerthanexpectedwithoutspacestotestcharbreaksforthosecases,checkingifworkingasexpected.
        \\
        \\Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
    ;
    var textBoxMultiEditMode: bool = false;

    var listViewScrollIndex: u32 = 0;
    var listViewActive: i32 = -1;

    var listViewExScrollIndex: u32 = 0;
    var listViewExActive: u32 = 2;
    var listViewExFocus: i32 = -1;

    // TODO: Convert this to zig
    //const char *listViewExList[8] = { "This", "is", "a", "list view", "with", "disable", "elements", "amazing!" };
    const listViewExList = [_][]const u8{ "This", "is", "a", "list view", "with", "disable", "elements", "amazing!" };

    var colorPickerValue: rl.Color = .red;

    var sliderValue: f32 = 50.0;
    var sliderBarValue: f32 = 60;
    var progressValue: f32 = 0.1;

    var forceSquaredChecked: bool = false;

    var alphaValue: f32 = 0.5;

    // var comboBoxActive: u32 = 1;
    var visualStyleActive: u32 = 1;
    var prevVisualStyleActive: u32 = 0;

    var toggleGroupActive: u32 = 0;
    var toggleSliderActive: u32 = 0;

    var viewScroll: rl.Vector2 = .{ .x = 0, .y = 0 };

    //----------------------------------------------------------------------------------

    // VVV This was commented out in the c code
    // Custom gui font loading
    //Font font = LoadFontEx("fonts/rainyhearts16.ttf", 12, 0, 0);
    //GuiSetFont(font);

    var exitWindow: bool = false;
    var showMessageBox: bool = false;

    var textInput: [256:0]u8 = [_:0]u8{0} ** 256;
    const textInputFileName: [256:0]u8 = [_:0]u8{0} ** 256; // Compiler thinks this should be const ?!?
    var showTextInputBox: bool = false;

    var alpha: f32 = 1.0;

    // VVV This was commented out in the c code
    // DEBUG: Testing how those two properties affect all controls!
    //GuiSetStyle(DEFAULT, TEXT_PADDING, 0);
    //GuiSetStyle(DEFAULT, TEXT_ALIGNMENT, TEXT_ALIGN_CENTER);

    //--------------------------------------------------------------------------------------
    rl.setTargetFPS(60);

    // Main game loop
    while (!exitWindow) {

        // Update
        //----------------------------------------------------------------------------------
        exitWindow = rl.windowShouldClose();

        if (rl.isKeyPressed(.escape))
            showMessageBox = !showMessageBox;

        if (rl.isKeyDown(.left_control) and rl.isKeyPressed(.s))
            showTextInputBox = true;

        // TODO: Fix
        // if (rl.isFileDropped()) {
        //     const droppedFiles = rl.loadDroppedFiles();
        //     defer rl.unloadDroppedFiles(droppedFiles);

        //     if ((droppedFiles.count > 0) and (rl.isFileExtension(droppedFiles.paths[0], ".rgs")))
        //         rg.loadStyle(droppedFiles.paths[0]);
        // }

        //alpha -= 0.002;
        if (alpha < 0) alpha = 0;
        if (rl.isKeyPressed(.space)) alpha = 1.0;

        rg.setAlpha(alpha);

        //progressValue += 0.002;
        if (rl.isKeyPressed(.left)) {
            progressValue -= 0.1;
        } else if (rl.isKeyPressed(.right)) {
            progressValue += 0.0;
        }
        progressValue = @max(0.0, @min(progressValue, 1.0));

        if (visualStyleActive != prevVisualStyleActive) {
            rg.loadStyleDefault();

            // TODO: Implement other styles  VVV
            // switch (visualStyleActive)
            // {
            //     case 0: break;      // Default style
            //     case 1: GuiLoadStyleJungle(); break;
            //     case 2: GuiLoadStyleLavanda(); break;
            //     case 3: GuiLoadStyleDark(); break;
            //     case 4: GuiLoadStyleBluish(); break;
            //     case 5: GuiLoadStyleCyber(); break;
            //     case 6: GuiLoadStyleTerminal(); break;
            //     case 7: GuiLoadStyleCandy(); break;
            //     case 8: GuiLoadStyleCherry(); break;
            //     case 9: GuiLoadStyleAshes(); break;
            //     case 10: GuiLoadStyleEnefete(); break;
            //     case 11: GuiLoadStyleSunny(); break;
            //     case 12: GuiLoadStyleAmber(); break;
            //     default: break;
            // }

            rg.setStyle(.label, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));

            prevVisualStyleActive = visualStyleActive;
        }

        //----------------------------------------------------------------------------------
        // Draw
        //----------------------------------------------------------------------------------
        {
            rl.beginDrawing();
            defer rl.endDrawing();

            rl.clearBackground(getColor(rg.getStyle(.default, .{ .default = .background_color })));

            // raygui: controls drawing
            //----------------------------------------------------------------------------------
            // Check all possible events that require GuiLock
            if (dropDown000EditMode or dropDown001EditMode) rg.lock();

            // First GUI column
            //rg.GuiSetStyle(CHECKBOX, TEXT_ALIGNMENT, TEXT_ALIGN_LEFT);        // <- commented out in original c code
            _ = rg.checkBox(.init(25, 108, 15, 15), "FORCE CHECK!", &forceSquaredChecked);

            rg.setStyle(.textbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.center));
            // rg.setStyle(.valueBox, .text_alignment, .TEXT_ALIGN_LEFT);       // <- commented out in original c code

            if (0 != rg.spinner(.init(25, 135, 125, 30), NULLSTRING, &spinner001Value, 0, 100, spinnerEditMode))
                spinnerEditMode = !spinnerEditMode;
            if (0 != rg.valueBox(.init(25, 175, 125, 30), NULLSTRING, &valueBox002Value, 0, 100, valueBoxEditMode))
                valueBoxEditMode = !valueBoxEditMode;
            rg.setStyle(.textbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
            if (0 != rg.textBox(.init(25, 215, 125, 30), textBoxText, 64, textBoxEditMode))
                textBoxEditMode = !textBoxEditMode;

            rg.setStyle(.button, .text_alignment, .TEXT_ALIGN_CENTER);

            if (rg.button(.init(25, 255, 125, 30), rg.iconText(.file_save, "Save file")))
                showTextInputBox = true;

            rg.groupBox(.init(25, 310, 125, 150), "STATES");
            //GuiLock();    // <- commented out in original c code
            rg.setState(.normal);
            rg.button(.init(30, 320, 115, 30), "NORMAL");
            rg.setState(.focused);
            rg.button(.init(30, 355, 115, 30), "FOCUSED");
            rg.setState(.pressed);
            rg.button(.init(30, 390, 115, 30), "#15#PRESSED");
            rg.setState(.disabled);
            rg.button(.init(30, 425, 115, 30), "DISABLED");

            rg.setState(.normal);
            //GuiUnlock();  // <- commented out in original c code

            rg.comboBox(
                .init(25, 480, 125, 30),
                "default;Jungle;Lavanda;Dark;Bluish;Cyber;Terminal;Candy;Cherry;Ashes;Enefete;Sunny;Amber",
                &visualStyleActive,
            );

            // NOTE: GuiDropdownBox must draw after any other control that can be covered on unfolding
            rg.unlock();
            rg.setStyle(.dropdownbox, .text_padding, 4);
            rg.setStyle(.dropdownbox, .text_alignment, .TEXT_ALIGN_LEFT);
            if (rg.dropdownBox(
                .{ 25, 65, 125, 30 },
                "#01#ONE;#02#TWO;#03#THREE;#04#FOUR",
                &dropDownBox001Active,
                dropDown001EditMode,
            )) {
                dropDown001EditMode = !dropDown001EditMode;
            }
            rg.setStyle(.dropdownbox, .text_alignment, .TEXT_ALIGN_LEFT);
            rg.setStyle(.dropdownbox, .text_padding, 0);

            if (rg.dropdownBox(.{ 25, 25, 125, 30 }, "ONE;TWO;THREE", &dropdownBox000Active, dropDown000EditMode)) {
                dropDown000EditMode = !dropDown000EditMode;
            }

            // Second GUI column
            //GuiSetStyle(LISTVIEW, LIST_ITEMS_BORDER_NORMAL, 1);   // <- commented out in original c code
            rg.listView(.{ 165, 25, 140, 124 }, "Charmander;Bulbasaur;#18#Squirtel;Pikachu;Eevee;Pidgey", &listViewScrollIndex, &listViewActive);
            rg.listViewEx(.{ 165, 162, 140, 184 }, listViewExList, 8, &listViewExScrollIndex, &listViewExActive, &listViewExFocus);
            rg.setStyle(.listview, .list_items_border_normal, 0);

            //GuiToggle((Rectangle){ 165, 400, 140, 25 }, "#1#ONE", &toggleGroupActive);    // <- commented out in original c code
            rg.toggleGroup(.{ 165, 360, 140, 24 }, "#1#ONE\n#3#TWO\n#8#THREE\n#23#", &toggleGroupActive);
            //GuiDisable();         // <- commented out in original c code
            rg.setStyle(.slider, .slider_padding, 2);
            rg.toggleSlider(.{ 165, 480, 140, 30 }, "ON;OFF", &toggleSliderActive);
            rg.setStyle(.slider, .slider_padding, 0);

            // Third GUI column
            rg.panel(.{ 320, 25, 225, 140 }, "Panel info");
            rg.colorPicker(.{ 320, 185, 196, 192 }, NULLSTRING, &colorPickerValue);

            //rg.disable();     // <- commented out in original c code
            rg.slider(.{ 365, 400, 165, 20 }, "TEST", rl.textFormat("%2.2f", .{sliderValue}), &sliderValue, -50, 100);
            rg.sliderBar(.{ 320, 430, 200, 20 }, NULLSTRING, rl.textFormat("%i", .{sliderBarValue}), &sliderBarValue, 0, 100);

            rg.progressBar(.{ 320, 460, 200, 20 }, NULLSTRING, rl.textFormat("%i%%", .{progressValue * 100}), &progressValue, 0.0, 1.0);
            rg.enable();

            // NOTE: View rectangle could be used to perform some scissor test
            var view: rl.Rectangle = 0; // TODO: Can this be undefined instead?
            rg.scrollPanel(.{ 560, 25, 102, 354 }, NULLSTRING, .{ 560, 25, 300, 1200 }, &viewScroll, &view);

            var mouseCell: rl.Vector2 = 0; // TODO: Can this be undefined instead?
            rg.grid(.{ 560, (25 + 180 + 195), 100, 120 }, NULLSTRING, 20, 3, &mouseCell);

            rg.colorBarAlpha(.{ 320, 490, 200, 30 }, NULLSTRING, &alphaValue);

            rg.setStyle(.default, .text_alignment_vertical, .TEXT_ALIGN_TOP); // WARNING: Word-wrap does not work as expected in case of no-top alignment
            rg.setStyle(.default, .text_wrap_mode, .TEXT_WRAP_WORD); // WARNING: If wrap mode enabled, text editing is not supported
            if (rg.textBox(.{ 678, 25, 258, 492 }, textBoxMultiText, 1024, textBoxMultiEditMode)) {
                textBoxMultiEditMode = !textBoxMultiEditMode;
            }
            rg.setStyle(.default, .text_wrap_mode, .TEXT_WRAP_NONE);
            rg.setStyle(.default, .text_alignment_vertical, .TEXT_ALIGN_MIDDLE);

            rg.setStyle(.default, .text_alignment, .TEXT_ALIGN_LEFT);
            rg.statusBar(.{ 0, (rl.getScreenHeight() - 20), rl.getScreenWidth(), 20 }, "This is a status bar");
            rg.setStyle(.default, .text_alignment, .TEXT_ALIGN_CENTER);
            //rg.setStyle(.statusbar, .text_indentation, 20);   // <- commented out in original c code

            if (showMessageBox) {
                rl.drawRectangle(0, 0, rl.getScreenWidth(), rl.getScreenHeight(), rl.fade(.ray_white, 0.8));

                const w: f32 = 250;
                const h: f32 = 100;
                const x: f32 = (rl.getScreenWidth() - w) / 2;
                const y: f32 = (rl.getScreenHeight() - h) / 2;
                const result = rg.messageBox(
                    .{ x, y, w, h },
                    rg.iconText(.exit, "Close Window"),
                    "Do you really want to exit?",
                    "Yes;No",
                );

                switch (result) {
                    0, 2 => showMessageBox = false,
                    1 => exitWindow = true,
                    else => unreachable, // Are there any other values? Only one way to find out!
                }
            }

            if (showTextInputBox) {
                rl.drawRectangle(0, 0, rl.getScreenWidth(), rl.getScreenHeight(), rl.fade(.ray_white, 0.8));

                const w: f32 = 240;
                const h: f32 = 140;
                const x: f32 = (rl.getScreenWidth() - w) / 2;
                const y: f32 = (rl.getScreenHeight() - h) / 2;
                const result = rg.messageBox(
                    .{ x, y, w, h },
                    rg.iconText(.exit, "Close Window"),
                    "Do you really want to exit?",
                    "Yes;No",
                );

                if (result == 1) {
                    // TODO: Validate textInput value and save

                    rl.textCopy(textInputFileName, textInput);
                }
                if ((result == 0) or (result == 1) or (result == 2)) {
                    showTextInputBox = false;
                    //rl.textCopy(textInput, "\0");
                    textInput[0] = 0;
                }
            }
            //----------------------------------------------------------------------------------
        }
    }

    return;
}
