/*
 *  SdefTypeWindow.m
 *  Sdef Editor
 *
 *  Created by Rainbow Team.
 *  Copyright © 2006 - 2007 Shadow Lab. All rights reserved.
 */

#import "SdefTypesEditor.h"
#import "SdefObjects.h"
#import "SdefClassManager.h"

@implementation SdefTypesEditor

#pragma mark -
- (void)awakeFromNib {
  NSString *addTypeLabel = NSLocalizedString(@"Add type", @"Button that adds a type to the list");
  NSString *removeTypeLabel = NSLocalizedString(@"Remove type", @"Button that removes the selected type");
  NSImageSymbolConfiguration *symbolConfiguration = [NSImageSymbolConfiguration configurationWithPointSize:14
                                                                                                      weight:NSFontWeightMedium];
  NSImage *addImage = [NSImage imageWithSystemSymbolName:@"plus" accessibilityDescription:addTypeLabel];
  NSImage *removeImage = [NSImage imageWithSystemSymbolName:@"minus" accessibilityDescription:removeTypeLabel];

  [addTypeButton setImage:[addImage imageWithSymbolConfiguration:symbolConfiguration]];
  [removeTypeButton setImage:[removeImage imageWithSymbolConfiguration:symbolConfiguration]];
  [addTypeButton setAlternateImage:nil];
  [removeTypeButton setAlternateImage:nil];
  [addTypeButton setBezelStyle:NSBezelStyleAccessoryBarAction];
  [removeTypeButton setBezelStyle:NSBezelStyleAccessoryBarAction];
  [addTypeButton setAccessibilityLabel:addTypeLabel];
  [removeTypeButton setAccessibilityLabel:removeTypeLabel];
  [addTypeButton setToolTip:addTypeLabel];
  [removeTypeButton setToolTip:removeTypeLabel];
}

- (IBAction)close:(id)sender {
  [sd_object willChangeValueForKey:@"type"];
  [sd_object didChangeValueForKey:@"type"];
  [super close:sender];
}

- (NSView *)field {
  return sd_field;
}
- (void)setField:(NSView *)field {
  sd_field = field;
}

- (SdefTypedObject *)object {
  return sd_object;
}
- (void)setObject:(SdefTypedObject *)object {
  sd_object = object;
}

- (NSArray *)types {
  if (!sd_types) {
    sd_types = [[sd_object classManager] types];
  }
  return sd_types;
}

@end
