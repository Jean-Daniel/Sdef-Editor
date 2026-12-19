/*
 *  SdefVerbValidator.m
 *  Sdef Editor
 *
 *  Created by Rainbow Team.
 *  Copyright © 2006 - 2007 Shadow Lab. All rights reserved.
 */

#import "SdefValidatorBase.h"

#import "SdefVerb.h"
#import "SdefArguments.h"

static void SdefAddNonStandardChildWarning(NSMutableArray *messages, NSObject<SdefObject> *node, NSString *childElement, NSString *parentElement) {
  [messages addObject:[SdefValidatorItem warningItemWithNode:node
                                                     message:NSLocalizedString(@"The <%@> child is not permitted inside <%@> by Apple's SDEF DTD.", @"SDEF validation warning for a child excluded by Apple's DTD"), childElement, parentElement]];
}

@implementation SdefVerb (SdefValidator)

- (void)validate:(NSMutableArray *)messages forVersion:(SdefVersion)vers {
  if (![self name])
    [messages addObject:[self invalidValue:nil forAttribute:@"name"]];
  
  NSString *code = [self code];
  if (!code) {
    [messages addObject:[self invalidValue:nil forAttribute:@"code"]];
  } else {
    BOOL invalid = YES;
    if ([code length] == 10) {
      if ([code hasPrefix:@"'"] && [code hasSuffix:@"'"])
        invalid = NO;
    } else if ([code length] == 8) {
      invalid = NO;
    } else if ([code length] == 18) {
      const char *str = [code UTF8String];
      if (str)
        invalid = (0 == strtol(str, NULL, 16));
    }
    if (invalid)
      [messages addObject:[self invalidValue:code forAttribute:@"code"]];
  }
  
  [_direct validate:messages forVersion:vers];
  [_result validate:messages forVersion:vers];
  
  [super validate:messages forVersion:vers];
}

@end

@implementation SdefParameter (SdefValidator)

- (BOOL)validateType { return YES; }
- (BOOL)validateCode { return YES; }

- (void)validate:(NSMutableArray *)messages forVersion:(SdefVersion)vers {
  if ([[self synonyms] count] > 0)
    SdefAddNonStandardChildWarning(messages, self, @"synonym", @"parameter");
  if ([[self xrefs] count] > 0)
    SdefAddNonStandardChildWarning(messages, self, @"xref", @"parameter");
  if ([self documentation])
    SdefAddNonStandardChildWarning(messages, self, @"documentation", @"parameter");
  if ([self accessGroup])
    SdefAddNonStandardChildWarning(messages, self, @"access-group", @"parameter");
  [super validate:messages forVersion:vers];
}

/* bugs: cocoa->key required */

@end

#pragma mark -
@implementation SdefDirectParameter (SdefValidator)

/* type optional but must be valid if exists */
- (BOOL)validateType { return [self type] != nil; }

- (void)validate:(NSMutableArray *)messages forVersion:(SdefVersion)vers {
  if ([self impl])
    SdefAddNonStandardChildWarning(messages, self, @"implementation", @"direct-parameter");
  if ([self accessGroup])
    SdefAddNonStandardChildWarning(messages, self, @"access-group", @"direct-parameter");
  if ([[self synonyms] count] > 0)
    SdefAddNonStandardChildWarning(messages, self, @"synonym", @"direct-parameter");
  if ([[self xrefs] count] > 0)
    SdefAddNonStandardChildWarning(messages, self, @"xref", @"direct-parameter");
  if ([self documentation])
    SdefAddNonStandardChildWarning(messages, self, @"documentation", @"direct-parameter");
  [super validate:messages forVersion:vers];
}

@end

#pragma mark -
@implementation SdefResult (SdefValidator)

/* type optional but must be valid if exists */
- (BOOL)validateType { return [self type] != nil; }

- (void)validate:(NSMutableArray *)messages forVersion:(SdefVersion)vers {
  if ([self hasType] && [self isOptional]) {
    [messages addObject:[SdefValidatorItem warningItemWithNode:self
                                                       message:NSLocalizedString(@"The 'optional' attribute on <result> is not permitted by Apple's SDEF DTD.", @"SDEF validation warning for a non-standard result attribute")]];
  }
  [super validate:messages forVersion:vers];
}

@end
