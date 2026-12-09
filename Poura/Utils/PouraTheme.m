#import "PouraTheme.h"

@implementation PouraTheme

+ (UIColor *)pouraCoffeeBrown {
    return [UIColor colorWithRed:0.48 green:0.32 blue:0.22 alpha:1.0];
}

+ (UIColor *)pouraCoffeeWashColor {
    return [UIColor colorWithRed:0.48 green:0.32 blue:0.22 alpha:0.12];
}

+ (UIColor *)pouraCanvasColor {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.07 green:0.06 blue:0.055 alpha:1.0];
        }
        return [UIColor colorWithRed:0.985 green:0.97 blue:0.945 alpha:1.0];
    }];
}

+ (UIColor *)pouraParchmentColor {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.12 green:0.105 blue:0.095 alpha:1.0];
        }
        return [UIColor colorWithRed:0.96 green:0.925 blue:0.88 alpha:1.0];
    }];
}

+ (UIColor *)pouraCardColor {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.16 green:0.135 blue:0.115 alpha:1.0];
        }
        return UIColor.whiteColor;
    }];
}

+ (UIFont *)pouraTitleFont { return [UIFont systemFontOfSize:36 weight:UIFontWeightBold]; }
+ (UIFont *)pouraHeadlineFont { return [UIFont systemFontOfSize:20 weight:UIFontWeightSemibold]; }
+ (UIFont *)pouraBodyFont { return [UIFont systemFontOfSize:16 weight:UIFontWeightRegular]; }
+ (UIFont *)pouraCaptionFont { return [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]; }

+ (void)pouraStyleStoryCard:(UIView *)view {
    view.backgroundColor = [self pouraCardColor];
    view.layer.cornerRadius = 18.0;
    view.layer.shadowColor = UIColor.blackColor.CGColor;
    view.layer.shadowOpacity = 0.07;
    view.layer.shadowRadius = 18.0;
    view.layer.shadowOffset = CGSizeMake(0, 10);
}

+ (void)pouraStyleInsetTile:(UIView *)view {
    view.backgroundColor = [self pouraParchmentColor];
    view.layer.cornerRadius = 16.0;
    view.layer.borderWidth = 1.0;
    view.layer.borderColor = [UIColor colorWithWhite:0 alpha:0.05].CGColor;
}

+ (void)pouraStyleNavigationController:(UINavigationController *)navigationController {
    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithOpaqueBackground];
    appearance.backgroundColor = [self pouraCanvasColor];
    appearance.shadowColor = UIColor.clearColor;
    appearance.titleTextAttributes = @{NSForegroundColorAttributeName: UIColor.labelColor};
    appearance.largeTitleTextAttributes = @{NSForegroundColorAttributeName: UIColor.labelColor};
    navigationController.navigationBar.standardAppearance = appearance;
    navigationController.navigationBar.scrollEdgeAppearance = appearance;
    navigationController.navigationBar.compactAppearance = appearance;
    navigationController.navigationBar.prefersLargeTitles = YES;
    navigationController.navigationBar.tintColor = [self pouraCoffeeBrown];
}

+ (UIButton *)pouraFilledButtonWithTitle:(NSString *)pouraTitle {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:pouraTitle forState:UIControlStateNormal];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    button.backgroundColor = [self pouraCoffeeBrown];
    button.layer.cornerRadius = 16;
    button.contentEdgeInsets = UIEdgeInsetsMake(15, 18, 15, 18);
    button.layer.shadowColor = [self pouraCoffeeBrown].CGColor;
    button.layer.shadowOpacity = 0.22;
    button.layer.shadowRadius = 12;
    button.layer.shadowOffset = CGSizeMake(0, 8);
    return button;
}

+ (UIButton *)pouraPillButtonWithTitle:(NSString *)pouraTitle systemImage:(NSString *)pouraSymbolName {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button setTitle:pouraTitle forState:UIControlStateNormal];
    [button setTitleColor:[self pouraCoffeeBrown] forState:UIControlStateNormal];
    if (pouraSymbolName.length) {
        [button setImage:[UIImage systemImageNamed:pouraSymbolName] forState:UIControlStateNormal];
        button.tintColor = [self pouraCoffeeBrown];
        button.imageEdgeInsets = UIEdgeInsetsMake(0, -3, 0, 3);
    }
    button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    button.backgroundColor = [self pouraCoffeeWashColor];
    button.layer.cornerRadius = 14;
    button.contentEdgeInsets = UIEdgeInsetsMake(11, 14, 11, 14);
    return button;
}

+ (UILabel *)pouraLabelWithText:(NSString *)pouraText font:(UIFont *)pouraFont color:(UIColor *)pouraColor {
    UILabel *label = [[UILabel alloc] init];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    label.text = pouraText;
    label.font = pouraFont;
    label.textColor = pouraColor;
    label.numberOfLines = 0;
    return label;
}

@end
