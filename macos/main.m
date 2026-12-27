#import <AppKit/AppKit.h>
#import "pulse.h"

static NSInteger worktreeCount(NSString *repo) {
    NSTask *task = [NSTask new];
    NSPipe *output = [NSPipe pipe];
    task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/git"];
    task.arguments = @[@"-C", repo, @"worktree", @"list", @"--porcelain", @"-z"];
    task.standardOutput = output;
    task.standardError = [NSFileHandle fileHandleWithNullDevice];
    NSError *error = nil;
    if (![task launchAndReturnError:&error]) return -1;
    NSData *data = [[output fileHandleForReading] readDataToEndOfFile];
    [task waitUntilExit];
    if (task.terminationStatus != 0 || blood_thread_enter() != 0) return -1;
    int32_t count = pulse_worktree_count((const uint8_t *)data.bytes, data.length);
    int32_t trap = blood_last_trap_code();
    blood_thread_leave();
    return trap == 0 && count > 0 ? count : -1;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        BOOL check = argc == 3 && strcmp(argv[1], "--check") == 0;
        if ((!check && argc != 2) || (check && argc != 3)) {
            fprintf(stderr, "Usage: Pulse [--check] REPOSITORY\n");
            return 2;
        }
        NSString *repo = [NSString stringWithUTF8String:argv[check ? 2 : 1]];
        if (!repo) return 2;
        NSInteger count = worktreeCount(repo);
        if (check) {
            if (count < 0) { fprintf(stderr, "Worktree observation unavailable\n"); return 1; }
            printf("%ld\n", (long)count);
            return 0;
        }
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        NSStatusItem *item = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
        item.button.title = count < 0 ? @"Pulse ?" : [NSString stringWithFormat:@"Pulse %ld", (long)count];
        NSMenu *menu = [NSMenu new];
        NSMenuItem *summary = [[NSMenuItem alloc] initWithTitle:count < 0 ? @"Worktree observation unavailable" : [NSString stringWithFormat:@"%ld registered worktrees", (long)count] action:nil keyEquivalent:@""];
        summary.enabled = NO;
        [menu addItem:summary];
        NSMenuItem *readOnly = [[NSMenuItem alloc] initWithTitle:@"Read-only · one-time snapshot" action:nil keyEquivalent:@""];
        readOnly.enabled = NO;
        [menu addItem:readOnly];
        [menu addItem:[NSMenuItem separatorItem]];
        [menu addItemWithTitle:@"Quit Pulse" action:@selector(terminate:) keyEquivalent:@"q"];
        item.menu = menu;
        [app run];
    }
    return 0;
}
