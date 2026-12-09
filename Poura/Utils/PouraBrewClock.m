#import "PouraBrewClock.h"

@implementation PouraBrewClock

+ (NSString *)pouraShortCupDate:(NSDate *)pouraDate {
    if (!pouraDate) { return @"-"; }
    static NSDateFormatter *pouraCupFormatter;
    static dispatch_once_t pouraClockOnce;
    dispatch_once(&pouraClockOnce, ^{
        pouraCupFormatter = [[NSDateFormatter alloc] init];
        pouraCupFormatter.dateStyle = NSDateFormatterMediumStyle;
        pouraCupFormatter.timeStyle = NSDateFormatterNoStyle;
    });
    return [pouraCupFormatter stringFromDate:pouraDate];
}

@end
