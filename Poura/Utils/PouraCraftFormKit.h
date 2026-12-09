#pragma once
#import <UIKit/UIKit.h>

@interface PouraCraftFormKit : NSObject
+ (UITextField *)pouraFieldWithHint:(NSString *)pouraHint keyboard:(UIKeyboardType)pouraKeyboard;
+ (NSDecimalNumber *)pouraDoseNumberFromText:(NSString *)pouraText;
@end
