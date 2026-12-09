#import "PouraCraftFormKit.h"
#import "PouraTheme.h"

@implementation PouraCraftFormKit

+ (UITextField *)pouraFieldWithHint:(NSString *)pouraHint keyboard:(UIKeyboardType)pouraKeyboard {
    UITextField *field = [[UITextField alloc] init];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    field.placeholder = pouraHint;
    field.keyboardType = pouraKeyboard;
    field.borderStyle = UITextBorderStyleNone;
    field.clearButtonMode = UITextFieldViewModeWhileEditing;
    field.backgroundColor = [PouraTheme pouraParchmentColor];
    field.layer.cornerRadius = 14;
    field.font = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
    field.textColor = UIColor.labelColor;
    UIView *spacer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 14, 1)];
    field.leftView = spacer;
    field.leftViewMode = UITextFieldViewModeAlways;
    [field.heightAnchor constraintGreaterThanOrEqualToConstant:48].active = YES;
    return field;
}

+ (NSDecimalNumber *)pouraDoseNumberFromText:(NSString *)pouraText {
    if (pouraText.length == 0) { return nil; }
    NSDecimalNumber *number = [NSDecimalNumber decimalNumberWithString:pouraText];
    if ([number isEqualToNumber:NSDecimalNumber.notANumber]) { return nil; }
    return number;
}

@end
