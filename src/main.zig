//! # raylib-zig [gui] example - controls_test_suite
//!
//! Example originally created with:
//!     raylib-zig  5.5-dev
//!     zig         0.15.0-dev.643+dc6ffc28b
//!
//! Zig port of the original written by raysan
//! https://github.com/raysan5/raygui/tree/master/examples/controls_test_suite
//!
//! LICENSE: zlib/libpng
//!
//! Copyright (c) 2016-2024 Ramon Santamaria (@raysan5)
//! Copyright (c) 2025 Vincent Dalstra

const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");
const rg_ext = @import("raygui_extension.zig");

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

// We can't pass null for non-optional pointers, so use this whenever that was done in the original code
const NULLSTRING = "";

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

    var dropdownBox000Active: i32 = 0;
    var dropDown000EditMode: bool = false;

    var dropDownBox001Active: i32 = 0;
    var dropDown001EditMode: bool = false;

    var spinner001Value: i32 = 0;
    var spinnerEditMode: bool = false;

    var valueBox002Value: i32 = 0;
    var valueBoxEditMode: bool = false;

    var textBoxText: [8:0]u8 = undefined;
    @memcpy(&textBoxText, "Text Box");
    var textBoxEditMode: bool = false;

    var textBoxMultiText: [551:0]u8 = undefined;
    @memcpy(
        &textBoxMultiText,
        \\Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
        \\
        \\Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.
        \\
        \\Thisisastringlongerthanexpectedwithoutspacestotestcharbreaksforthosecases,checkingifworkingasexpected.
        \\
        \\Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
        ,
    );
    var textBoxMultiEditMode: bool = false;

    var listViewScrollIndex: i32 = 0;
    var listViewActive: i32 = -1;

    var listViewExScrollIndex: i32 = 0;
    var listViewExActive: i32 = 2;
    var listViewExFocus: i32 = -1;

    // TODO: Convert this to zig
    //const char *listViewExList[8] = { "This", "is", "a", "list view", "with", "disable", "elements", "amazing!" };
    var listViewExList = [_][*:0]const u8{ "This", "is", "a", "list view", "with", "disable", "elements", "amazing!" };

    var colorPickerValue: rl.Color = .red;

    var sliderValue: f32 = 50.0;
    var sliderBarValue: f32 = 60;
    var progressValue: f32 = 0.1;

    var forceSquaredChecked: bool = false;

    var alphaValue: f32 = 0.5;

    // var comboBoxActive: i32 = 1;
    var visualStyleActive: i32 = 0;
    var prevVisualStyleActive: i32 = 0;

    var toggleGroupActive: i32 = 0;
    var toggleSliderActive: i32 = 0;

    var viewScroll: rl.Vector2 = .init(0, 0);

    //----------------------------------------------------------------------------------

    // VVV This was commented out in the c code
    // Custom gui font loading
    //Font font = LoadFontEx("fonts/rainyhearts16.ttf", 12, 0, 0);
    //GuiSetFont(font);

    var exitWindow: bool = false;
    var showMessageBox: bool = false;

    var textInput: [256:0]u8 = [_:0]u8{0} ** 256;
    // const textInputFileName: [256:0]u8 = [_:0]u8{0} ** 256; // Compiler thinks this should be const ?!?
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

        if (rl.isFileDropped()) {
            const droppedFiles = rl.loadDroppedFiles();
            defer rl.unloadDroppedFiles(droppedFiles);

            // Convert null-terminated [*c] into something we can use
            const droppedFile: [:0]u8 = std.mem.span(droppedFiles.paths[0]);

            if ((droppedFiles.count > 0) and (rl.isFileExtension(droppedFile, ".rgs")))
                rg.loadStyle(droppedFile);
        }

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
            if (showTextInputBox) rg.lock();

            // First GUI column
            //rg.GuiSetStyle(CHECKBOX, TEXT_ALIGNMENT, TEXT_ALIGN_LEFT);        // <- commented out in original c code
            _ = rg.checkBox(.init(25, 108, 15, 15), "FORCE CHECK!", &forceSquaredChecked);

            rg.setStyle(.textbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.center));
            // rg.setStyle(.valueBox, .text_alignment, @intFromEnum(rg.TextAlignment.left));       // <- commented out in original c code

            if (0 != rg.spinner(.init(25, 135, 125, 30), NULLSTRING, &spinner001Value, 0, 100, spinnerEditMode))
                spinnerEditMode = !spinnerEditMode;
            if (0 != rg.valueBox(.init(25, 175, 125, 30), NULLSTRING, &valueBox002Value, 0, 100, valueBoxEditMode))
                valueBoxEditMode = !valueBoxEditMode;
            rg.setStyle(.textbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
            if (rg.textBox(.init(25, 215, 125, 30), &textBoxText, 64, textBoxEditMode))
                textBoxEditMode = !textBoxEditMode;

            rg.setStyle(.button, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.center));

            if (rg.button(.init(25, 255, 125, 30), rg.iconText(@intFromEnum(rg.IconName.file_save), "Save file")))
                showTextInputBox = true;

            _ = rg.groupBox(.init(25, 310, 125, 150), "STATES");
            //GuiLock();    // <- commented out in original c code
            rg.setState(@intFromEnum(rg.State.normal));
            _ = rg.button(.init(30, 320, 115, 30), "NORMAL");
            rg.setState(@intFromEnum(rg.State.focused));
            _ = rg.button(.init(30, 355, 115, 30), "FOCUSED");
            rg.setState(@intFromEnum(rg.State.pressed));
            _ = rg.button(.init(30, 390, 115, 30), "#15#PRESSED");
            rg.setState(@intFromEnum(rg.State.disabled));
            _ = rg.button(.init(30, 425, 115, 30), "DISABLED");

            rg.setState(@intFromEnum(rg.State.normal));
            //GuiUnlock();  // <- commented out in original c code

            _ = rg.comboBox(
                .init(25, 480, 125, 30),
                "default;Jungle;Lavanda;Dark;Bluish;Cyber;Terminal;Candy;Cherry;Ashes;Enefete;Sunny;Amber",
                &visualStyleActive,
            );

            // NOTE: GuiDropdownBox must draw after any other control that can be covered on unfolding
            if (dropDown000EditMode or dropDown001EditMode) rg.unlock();
            if (showTextInputBox) rg.lock(); // Stay locked

            rg.setStyle(.dropdownbox, .{ .control = .text_alignment }, 4);
            rg.setStyle(.dropdownbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
            if (0 != rg.dropdownBox(
                .init(25, 65, 125, 30),
                "#01#ONE;#02#TWO;#03#THREE;#04#FOUR",
                &dropDownBox001Active,
                dropDown001EditMode,
            )) {
                dropDown001EditMode = !dropDown001EditMode;
            }
            rg.setStyle(.dropdownbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
            rg.setStyle(.dropdownbox, .{ .control = .text_alignment }, 0);

            if (0 != rg.dropdownBox(.init(25, 25, 125, 30), "ONE;TWO;THREE", &dropdownBox000Active, dropDown000EditMode)) {
                dropDown000EditMode = !dropDown000EditMode;
            }

            // Second GUI column
            //GuiSetStyle(LISTVIEW, LIST_ITEMS_BORDER_NORMAL, 1);   // <- commented out in original c code
            _ = rg.listView(.init(165, 25, 140, 124), "Charmander;Bulbasaur;#18#Squirtel;Pikachu;Eevee;Pidgey", &listViewScrollIndex, &listViewActive);
            _ = rg.listViewEx(.init(165, 162, 140, 184), &listViewExList, &listViewExScrollIndex, &listViewExActive, &listViewExFocus);
            rg_ext.setStyleListView(.list_items_border_normal, 0);

            //GuiToggle((Rectangle){ 165, 400, 140, 25 }, "#1#ONE", &toggleGroupActive);    // <- commented out in original c code
            _ = rg.toggleGroup(.init(165, 360, 140, 24), "#1#ONE\n#3#TWO\n#8#THREE\n#23#", &toggleGroupActive);
            //GuiDisable();         // <- commented out in original c code
            rg_ext.setStyleSlider(.slider_padding, 2);
            _ = rg.toggleSlider(.init(165, 480, 140, 30), "ON;OFF", &toggleSliderActive);
            rg_ext.setStyleSlider(.slider_padding, 0);

            // Third GUI column
            _ = rg.panel(.init(320, 25, 225, 140), "Panel info");
            _ = rg.colorPicker(.init(320, 185, 196, 192), NULLSTRING, &colorPickerValue);

            //rg.disable();     // <- commented out in original c code
            _ = rg.slider(.init(365, 400, 165, 20), "TEST", rl.textFormat("%2.2f", .{sliderValue}), &sliderValue, -50, 100);
            _ = rg.sliderBar(.init(320, 430, 200, 20), NULLSTRING, rl.textFormat("%i", .{sliderBarValue}), &sliderBarValue, 0, 100);

            _ = rg.progressBar(.init(320, 460, 200, 20), NULLSTRING, rl.textFormat("%i%%", .{progressValue * 100}), &progressValue, 0.0, 1.0);
            rg.enable();

            // NOTE: View rectangle could be used to perform some scissor test
            var view: rl.Rectangle = .init(0, 0, 0, 0); // TODO: Can this be undefined instead?
            _ = rg.scrollPanel(.init(560, 25, 102, 354), NULLSTRING, .init(560, 25, 300, 1200), &viewScroll, &view);

            var mouseCell: rl.Vector2 = .init(0, 0); // TODO: Can this be undefined instead?
            _ = rg.grid(.init(560, (25 + 180 + 195), 100, 120), NULLSTRING, 20, 3, &mouseCell);

            _ = rg.colorBarAlpha(.init(320, 490, 200, 30), NULLSTRING, &alphaValue);

            rg.setStyle(.default, .{ .default = .text_alignment_vertical }, @intFromEnum(rg.TextAlignmentVertical.top)); // WARNING: Word-wrap does not work as expected in case of no-top alignment
            rg.setStyle(.default, .{ .default = .text_wrap_mode }, @intFromEnum(rg.TextWrapMode.word)); // WARNING: If wrap mode enabled, text editing is not supported
            if (rg.textBox(.init(678, 25, 258, 492), &textBoxMultiText, textBoxMultiText.len, textBoxMultiEditMode)) {
                textBoxMultiEditMode = !textBoxMultiEditMode;
            }
            rg.setStyle(.default, .{ .default = .text_wrap_mode }, @intFromEnum(rg.TextWrapMode.none));
            rg.setStyle(.default, .{ .default = .text_alignment_vertical }, @intFromEnum(rg.TextAlignmentVertical.middle));

            rg.setStyle(.default, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
            _ = rg.statusBar(.init(0, @floatFromInt(rl.getScreenHeight() - 20), @floatFromInt(rl.getScreenWidth()), 20), "This is a status bar");
            rg.setStyle(.default, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.center));
            //rg.setStyle(.statusbar, .text_indentation, 20);   // <- commented out in original c code

            if (showMessageBox) {
                rl.drawRectangle(0, 0, rl.getScreenWidth(), rl.getScreenHeight(), rl.fade(.ray_white, 0.8));

                const w: f32 = 250;
                const h: f32 = 100;
                const x: f32 = (@as(f32, @floatFromInt(rl.getScreenWidth())) - w) / 2;
                const y: f32 = (@as(f32, @floatFromInt(rl.getScreenHeight())) - h) / 2;
                const result = rg.messageBox(
                    .init(x, y, w, h),
                    rg.iconText(@intFromEnum(rg.IconName.exit), "Close Window"),
                    "Do you really want to exit?",
                    "Yes;No",
                );

                switch (result) {
                    0, 2 => showMessageBox = false,
                    1 => exitWindow = true,
                    else => unreachable, // Are there any other values? Only one way to find out!
                }
            }

            // So when I was testing this, I found that the ext input box could not be edited. After some time spent trying to debug it,
            // I went and compiled the original c prject to check what it was doing (which I really should have done to begin with...)
            // Turns out it had the same behaviour. So yeah, not a bug with the zig conversion I guess.
            // Would be nice to fix it.
            if (showTextInputBox) {
                rg.unlock();

                // Temporary fix until raygui.h receives fix: https://github.com/raysan5/raygui/pull/510
                const prevTextBoxAlignment = rg.getStyle(.textbox, .{ .control = .text_alignment });
                rg.setStyle(.textbox, .{ .control = .text_alignment }, @intFromEnum(rg.TextAlignment.left));
                defer rg.setStyle(.textbox, .{ .control = .text_alignment }, prevTextBoxAlignment);

                rl.drawRectangle(0, 0, rl.getScreenWidth(), rl.getScreenHeight(), rl.fade(.ray_white, 0.8));

                const w: f32 = 240;
                const h: f32 = 140;
                const x: f32 = (@as(f32, @floatFromInt(rl.getScreenWidth())) - w) / 2;
                const y: f32 = (@as(f32, @floatFromInt(rl.getScreenHeight())) - h) / 2;
                const result = rg.textInputBox(
                    .init(x, y, w, h),
                    rg.iconText(@intFromEnum(rg.IconName.file_save), "Save file as..."),
                    "Introduce output file name:",
                    "Ok;Cancel",
                    &textInput,
                    (textInput.len - 1),
                    null,
                );

                if (result == 1) {
                    // TODO: Validate textInput value and save

                    // TODO: Fix tshis code VVV
                    // rl.textCopy(textInputFileName, textInput);
                }

                if ((result == 0) or (result == 1) or (result == 2)) {
                    showTextInputBox = false;
                    //rl.textCopy(textInput, "\0");
                    textInput[0] = 0;
                }
            }
            //----------------------------------------------------------------------------------

            std.debug.assert(!rg.isLocked()); // Did we forgot to unlock something?
        }
    }

    return;
}
