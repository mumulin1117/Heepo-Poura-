#import "PouraTuneTrailCell.h"
#import "PouraTheme.h"
#import "PouraBrewClock.h"

@interface PouraTuneTrailCell ()
@property (nonatomic, strong) UILabel *brewTryTitleLabel;
@property (nonatomic, strong) UILabel *brewTryMethodLabel;
@property (nonatomic, strong) UILabel *brewTryAdjustLabel;
@property (nonatomic, strong) UILabel *brewTryRatingBadge;
@property (nonatomic, strong) UILabel *brewTryTasteLabel;
@end

@implementation PouraTuneTrailCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        _brewTryTitleLabel = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:21 weight:UIFontWeightBold] color:UIColor.labelColor];
        _brewTryTitleLabel.numberOfLines = 1;
        _brewTryTitleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _brewTryMethodLabel = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
        _brewTryMethodLabel.numberOfLines = 1;
        _brewTryMethodLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _brewTryAdjustLabel = [PouraTheme pouraLabelWithText:@"" font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
        _brewTryAdjustLabel.numberOfLines = 1;
        _brewTryAdjustLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _brewTryTasteLabel = [PouraTheme pouraLabelWithText:@"" font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
        _brewTryTasteLabel.numberOfLines = 1;
        _brewTryTasteLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        _brewTryRatingBadge = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:14 weight:UIFontWeightSemibold] color:[PouraTheme pouraCoffeeBrown]];
        _brewTryRatingBadge.textAlignment = NSTextAlignmentCenter;
        _brewTryRatingBadge.backgroundColor = [PouraTheme pouraCoffeeWashColor];
        _brewTryRatingBadge.layer.cornerRadius = 13;
        _brewTryRatingBadge.layer.masksToBounds = YES;
        [_brewTryRatingBadge.widthAnchor constraintGreaterThanOrEqualToConstant:56].active = YES;
        [_brewTryRatingBadge.heightAnchor constraintEqualToConstant:30].active = YES;
        UIStackView *titleRow = [[UIStackView alloc] initWithArrangedSubviews:@[_brewTryTitleLabel, _brewTryRatingBadge]];
        titleRow.translatesAutoresizingMaskIntoConstraints = NO;
        titleRow.axis = UILayoutConstraintAxisHorizontal;
        titleRow.spacing = 12;
        titleRow.alignment = UIStackViewAlignmentCenter;
        [_brewTryTitleLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
        UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"slider.horizontal.3"]];
        icon.translatesAutoresizingMaskIntoConstraints = NO;
        icon.tintColor = [PouraTheme pouraCoffeeBrown];
        icon.contentMode = UIViewContentModeScaleAspectFit;
        UIView *iconWrap = [[UIView alloc] init];
        iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
        iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
        iconWrap.layer.cornerRadius = 24;
        [iconWrap addSubview:icon];
        UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
        chevron.translatesAutoresizingMaskIntoConstraints = NO;
        chevron.tintColor = [PouraTheme pouraCoffeeBrown];
        chevron.contentMode = UIViewContentModeScaleAspectFit;
        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[titleRow, _brewTryMethodLabel, _brewTryAdjustLabel, _brewTryTasteLabel]];
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        stack.axis = UILayoutConstraintAxisVertical;
        stack.spacing = 7;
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
            [card.heightAnchor constraintEqualToConstant:132],
            [iconWrap.widthAnchor constraintEqualToConstant:48],
            [iconWrap.heightAnchor constraintEqualToConstant:48],
            [icon.widthAnchor constraintEqualToConstant:21],
            [icon.heightAnchor constraintEqualToConstant:21],
            [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
            [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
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

- (void)tuneWithBrewTry:(BrewTry *)pouraBrew {
    NSString *ratio = pouraBrew.ratio ? [NSString stringWithFormat:@"1:%@", pouraBrew.ratio] : @"ratio -";
    self.brewTryTitleLabel.text = pouraBrew.beanName ?: @"Bean";
    self.brewTryMethodLabel.text = [NSString stringWithFormat:@"%@  /  %@  /  %@", pouraBrew.method ?: @"Brew", ratio, [PouraBrewClock pouraShortCupDate:pouraBrew.createdAt]];
    self.brewTryAdjustLabel.text = pouraBrew.adjustmentNote.length ? [NSString stringWithFormat:@"Adjust: %@", pouraBrew.adjustmentNote] : @"No Adjust Notes Yet";
    self.brewTryTasteLabel.text = pouraBrew.tasteNote.length ? [NSString stringWithFormat:@"Taste: %@", pouraBrew.tasteNote] : @"No Taste Notes Yet";
    self.brewTryRatingBadge.text = [NSString stringWithFormat:@"%@/5", pouraBrew.rating ?: @0];
}

@end
