#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

extern NSNotificationName const PouraCupValueBalanceDidChangeNotification;

@interface PouraCupValueBank : NSObject

@property (class, nonatomic, readonly) PouraCupValueBank *sharedBank;
@property (nonatomic, readonly) NSInteger cupValueBalance;

- (void)addCupValueAmount:(NSInteger)pouraCupValueAmount;
- (BOOL)canSpendCupValueAmount:(NSInteger)pouraCupValueAmount;
- (BOOL)spendCupValueAmount:(NSInteger)pouraCupValueAmount;

@end

NS_ASSUME_NONNULL_END
