#pragma once
#import <UIKit/UIKit.h>

@interface PouraTheme : NSObject

+ (UIColor *)pouraCoffeeBrown;
+ (UIColor *)pouraCoffeeWashColor;
+ (UIColor *)pouraCanvasColor;
+ (UIColor *)pouraParchmentColor;
+ (UIColor *)pouraCardColor;
+ (UIFont *)pouraTitleFont;
+ (UIFont *)pouraHeadlineFont;
+ (UIFont *)pouraBodyFont;
+ (UIFont *)pouraCaptionFont;
+ (void)pouraStyleStoryCard:(UIView *)view;
+ (void)pouraStyleInsetTile:(UIView *)view;
+ (void)pouraStyleNavigationController:(UINavigationController *)navigationController;
+ (UIButton *)pouraFilledButtonWithTitle:(NSString *)pouraTitle;
+ (UIButton *)pouraPillButtonWithTitle:(NSString *)pouraTitle systemImage:(NSString *)pouraSymbolName;
+ (UILabel *)pouraLabelWithText:(NSString *)pouraText font:(UIFont *)pouraFont color:(UIColor *)pouraColor;

@end
