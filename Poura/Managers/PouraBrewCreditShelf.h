#pragma once
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^PouraBrewCreditProductsBlock)(NSArray<SKProduct *> *pouraBrewCreditProducts, NSError * _Nullable pouraSteepError);
typedef void (^PouraBrewCreditPurchaseBlock)(BOOL pouraPurchaseFinished, NSString * _Nullable pouraMessage);

@interface PouraBrewCreditShelf : NSObject

@property (class, nonatomic, readonly) PouraBrewCreditShelf *sharedShelf;
@property (nonatomic, readonly) NSArray<NSString *> *brewCreditProductIdentifiers;

- (NSInteger)cupValueAmountForProductIdentifier:(NSString *)pouraProductIdentifier;
- (NSString *)brewCreditPriceTextForProductIdentifier:(NSString *)pouraProductIdentifier;
- (void)fetchBrewCreditProductsWithCompletion:(PouraBrewCreditProductsBlock)pouraCompletion;
- (void)pouraBuyBrewCreditProduct:(SKProduct *)pouraProduct completion:(PouraBrewCreditPurchaseBlock)pouraCompletion;

@end

NS_ASSUME_NONNULL_END
