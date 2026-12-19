/*
 *  Preferences.m
 *  Sdef Editor
 *
 *  Created by Rainbow Team.
 *  Copyright © 2006 - 2007 Shadow Lab. All rights reserved.
 */

#import "Preferences.h"

static NSString *SdefToolPathForName(NSString *toolName) {
  NSTask *task = [[NSTask alloc] init];
  NSPipe *standardOutput = [NSPipe pipe];
  NSPipe *standardError = [NSPipe pipe];

  [task setLaunchPath:@"/usr/bin/xcrun"];
  [task setArguments:@[@"--find", toolName]];
  [task setStandardOutput:standardOutput];
  [task setStandardError:standardError];

  NSError *launchError = nil;
  if (![task launchAndReturnError:&launchError]) {
    NSLog(@"Unable to locate %@ using xcrun: %@", toolName, launchError);
    return nil;
  }

  NSData *output = [[standardOutput fileHandleForReading] readDataToEndOfFile];
  NSData *errorOutput = [[standardError fileHandleForReading] readDataToEndOfFile];
  [task waitUntilExit];

  if ([task terminationStatus] != 0) {
    NSString *message = [[NSString alloc] initWithData:errorOutput encoding:NSUTF8StringEncoding];
    NSLog(@"xcrun could not locate %@: %@", toolName, message);
    return nil;
  }

  NSString *path = [[NSString alloc] initWithData:output encoding:NSUTF8StringEncoding];
  path = [path stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
  if (![[NSFileManager defaultManager] isExecutableFileAtPath:path]) {
    NSLog(@"xcrun resolved %@ to a non-executable path: %@", toolName, path);
    return nil;
  }
  return path;
}

static BOOL SdefToolPathIsValid(NSString *path) {
  return ![path length] || [[NSFileManager defaultManager] isExecutableFileAtPath:path];
}

@implementation Preferences

@synthesize sdp = _sdp;
@synthesize rez = _rez;

- (id)init {
  if (self = [super init]) {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *sdpPath = [defaults stringForKey:@"SdefSdpToolPath"];
    NSString *rezPath = [defaults stringForKey:@"SdefRezToolPath"];

    if (!sdpPath || [sdpPath hasPrefix:@"/Developer/usr/bin/"]) {
      sdpPath = SdefToolPathForName(@"sdp");
    }
    if (!rezPath || [rezPath hasPrefix:@"/Developer/usr/bin/"]) {
      rezPath = SdefToolPathForName(@"Rez");
    }

    if (sdpPath) {
      [defaults setObject:sdpPath forKey:@"SdefSdpToolPath"];
    } else {
      [defaults removeObjectForKey:@"SdefSdpToolPath"];
    }
    if (rezPath) {
      [defaults setObject:rezPath forKey:@"SdefRezToolPath"];
    } else {
      [defaults removeObjectForKey:@"SdefRezToolPath"];
    }

    [self setSdp:sdpPath];
    [self setRez:rezPath];
  }
  return self;
}

#pragma mark -
- (BOOL)windowShouldClose:(id)sender {
  NSString *sdpPath = [[self sdp] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
  NSString *rezPath = [[self rez] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

  if (!SdefToolPathIsValid(sdpPath)) {
    if (NSModalResponseOK != NSRunAlertPanel(@"The sdp Tool path could not be setted because it is not valid!",
                                             @"The path you set for sdp tool is not valid. Choose a valid path or use build-in tool.",
                                             @"Ignore", @"Change", nil))
      return NO;
  }

  if (!SdefToolPathIsValid(rezPath)) {
    if (NSModalResponseOK != NSRunAlertPanel(@"The Rez Tool path could not be setted because it is not valid!",
                                              @"The path you set for Rez tool is not valid. Choose a valid path or use build-in tool.",
                                              @"Ignore", @"Change", nil))
      return NO;
  }

  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  if ([sdpPath length]) {
    [defaults setObject:sdpPath forKey:@"SdefSdpToolPath"];
  } else {
    [defaults removeObjectForKey:@"SdefSdpToolPath"];
  }
  if ([rezPath length]) {
    [defaults setObject:rezPath forKey:@"SdefRezToolPath"];
  } else {
    [defaults removeObjectForKey:@"SdefRezToolPath"];
  }
  [defaults synchronize];
  return YES;
}

@end
