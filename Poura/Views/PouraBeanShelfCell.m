#import "tastingDiary.h"
#import "PouraBeanShelfCell.h"
#import "PouraTheme.h"

@interface PouraBeanShelfCell ()
@property (nonatomic, strong) UILabel *beanNameLabel;
@property (nonatomic, strong) UILabel *beanOriginTrailLabel;
@property (nonatomic, strong) UILabel *beanCupTraceLabel;
@property (nonatomic, strong) UILabel *beanRatingBadge;
@property (nonatomic, strong) UIImageView *beanLeafIcon;
@end

@implementation PouraBeanShelfCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        _beanLeafIcon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"leaf.fill"]];
        _beanLeafIcon.translatesAutoresizingMaskIntoConstraints = NO;
        _beanLeafIcon.tintColor = [PouraTheme pouraCoffeeBrown];
        _beanLeafIcon.contentMode = UIViewContentModeScaleAspectFit;
        UIView *iconWrap = [[UIView alloc] init];
        iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
        iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
        iconWrap.layer.cornerRadius = 24;
        [iconWrap addSubview:_beanLeafIcon];

        _beanNameLabel = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:21 weight:UIFontWeightBold] color:UIColor.labelColor];
        _beanNameLabel.numberOfLines = 1;
        _beanNameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _beanOriginTrailLabel = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
        _beanOriginTrailLabel.numberOfLines = 1;
        _beanOriginTrailLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _beanCupTraceLabel = [PouraTheme pouraLabelWithText:@"" font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
        _beanCupTraceLabel.numberOfLines = 1;
        _beanCupTraceLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _beanRatingBadge = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold] color:[PouraTheme pouraCoffeeBrown]];
        _beanRatingBadge.textAlignment = NSTextAlignmentCenter;
        _beanRatingBadge.backgroundColor = [PouraTheme pouraCoffeeWashColor];
        _beanRatingBadge.layer.cornerRadius = 13;
        _beanRatingBadge.layer.masksToBounds = YES;
        [_beanRatingBadge.widthAnchor constraintGreaterThanOrEqualToConstant:56].active = YES;
        [_beanRatingBadge.heightAnchor constraintEqualToConstant:30].active = YES;
        UIStackView *titleRow = [[UIStackView alloc] initWithArrangedSubviews:@[_beanNameLabel, _beanRatingBadge]];
        titleRow.translatesAutoresizingMaskIntoConstraints = NO;
        titleRow.axis = UILayoutConstraintAxisHorizontal;
        titleRow.spacing = 12;
        titleRow.alignment = UIStackViewAlignmentCenter;
        [_beanNameLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[titleRow, _beanOriginTrailLabel, _beanCupTraceLabel]];
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        stack.axis = UILayoutConstraintAxisVertical;
        stack.spacing = 7;
        UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
        chevron.translatesAutoresizingMaskIntoConstraints = NO;
        chevron.tintColor = [PouraTheme pouraCoffeeBrown];
        chevron.contentMode = UIViewContentModeScaleAspectFit;
        UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, stack, chevron]];
        row.translatesAutoresizingMaskIntoConstraints = NO;
        row.axis = UILayoutConstraintAxisHorizontal;
        row.spacing = 13;
        row.alignment = UIStackViewAlignmentCenter;
        UIView *card = [[UIView alloc] init];
        card.translatesAutoresizingMaskIntoConstraints = NO;
        [PouraTheme pouraStyleStoryCard:card];
        [self.contentView addSubview:card];
        [card addSubview:row];
        [NSLayoutConstraint activateConstraints:@[
            [card.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:6],
            [card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
            [card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
            [card.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-6],
            [card.heightAnchor constraintEqualToConstant:112],
            [iconWrap.widthAnchor constraintEqualToConstant:48],
            [iconWrap.heightAnchor constraintEqualToConstant:48],
            [_beanLeafIcon.widthAnchor constraintEqualToAnchor:iconWrap.widthAnchor],
            [_beanLeafIcon.heightAnchor constraintEqualToAnchor:iconWrap.heightAnchor],
            [_beanLeafIcon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
            [_beanLeafIcon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
            [chevron.widthAnchor constraintEqualToConstant:12],
            [chevron.heightAnchor constraintEqualToConstant:18],
            [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
            [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
            [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-15],
            [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16]
        ]];
    }
    return self;
}

- (void)steepWithCoffeeBean:(CoffeeBean *)pouraBean latestBrewTrace:(NSString *)pouraLatestBrewTrace {
    [tastingDiary internalBeanColor:self.beanLeafIcon brewingParameterRange:pouraBean];
    self.beanNameLabel.text = pouraBean.name.length ? pouraBean.name : @"Unnamed Bean";
    self.beanOriginTrailLabel.text = [NSString stringWithFormat:@"%@  |  %@  |  %@", pouraBean.origin ?: @"Origin", pouraBean.roastLevel ?: @"Roast", pouraBean.process ?: @"Process"];
    self.beanCupTraceLabel.text = [NSString stringWithFormat:@"%@ left  |  Last Brew %@", pouraBean.remainingGrams ? [NSString stringWithFormat:@"%@g", pouraBean.remainingGrams] : @"grams not set", pouraLatestBrewTrace ?: @"-"];
    self.beanRatingBadge.text = [NSString stringWithFormat:@"%@/5", pouraBean.rating ?: @0];
}

@end
