#import "PouraCupValueBank.h"
#import "beanArchive.h"

NSNotificationName const PouraCupValueBalanceDidChangeNotification = @"poura_cup_value_balance_did_change";


@implementation PouraCupValueBank

+ (PouraCupValueBank *)sharedBank {
    static PouraCupValueBank *pouraBank;
    static dispatch_once_t pouraBankOnce;
    dispatch_once(&pouraBankOnce, ^{ pouraBank = [[PouraCupValueBank alloc] init]; });
    return pouraBank;
}

- (NSInteger)cupValueBalance {
    return [beanArchive dripTray].referenceWeight;
}

- (void)addCupValueAmount:(NSInteger)pouraCupValueAmount {
    if (pouraCupValueAmount <= 0) { return; }
    if ([[beanArchive dripTray] doseComparison:pouraCupValueAmount freshHay:nil keyLime:nil]) {
        [NSNotificationCenter.defaultCenter postNotificationName:PouraCupValueBalanceDidChangeNotification object:self];
    }
}

- (BOOL)canSpendCupValueAmount:(NSInteger)pouraCupValueAmount {
    return pouraCupValueAmount > 0 && self.cupValueBalance >= pouraCupValueAmount;
}

- (BOOL)spendCupValueAmount:(NSInteger)pouraCupValueAmount {
    if (![self canSpendCupValueAmount:pouraCupValueAmount]) { return NO; }
    if (![[beanArchive dripTray] doseComparison:-pouraCupValueAmount freshHay:nil keyLime:nil]) return NO;
    [NSNotificationCenter.defaultCenter postNotificationName:PouraCupValueBalanceDidChangeNotification object:self];
    return YES;
}

@end
