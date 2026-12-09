#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface brewCreditProductIdentifiers : NSObject <SKProductsRequestDelegate, SKPaymentTransactionObserver>

@property (class, nonatomic, readonly) brewCreditProductIdentifiers *sharedShelf;
@property (nonatomic, copy, nullable) BOOL (^brewCreditPurchaseCompletions)(NSString *, NSDictionary<NSString *, id> *);
@property (nonatomic, readonly) BOOL pouraTasteValue;

- (void)beginBeanCard;
- (BOOL)ownsTransaction:(SKPaymentTransaction *)transaction;
- (void)cupValueAmountForProductIdentifier:(NSString *)cupTitle;
- (void)etchedVolumeMark:(NSString *)sampleHeekoCode originFlavorMatrix:(NSString *)parainemaLot;
- (void)reloadBrews;
- (void)reloadBrews:(BOOL)refreshCards
               cupSymbol:(nullable NSString *)cupValueAmountForProductIdentifier
                          pouraCompletion:(nullable dispatch_block_t)pouraCompletion;
- (void)spendCupValueAmount:(NSString *)cupValueAmountForProductIdentifier
       tasteType:(NSString *)pouraFailBrewCreditPurchase
            keyboard:(NSString *)cupTitle
                       pouraCompletion:(dispatch_block_t)pouraCompletion;

@end

@interface pouraShelfRequest : NSObject <SKRequestDelegate>

@property (class, nonatomic, readonly) pouraShelfRequest *sharedShelf;

- (void)fetchBrewCreditProductsWithCompletion:(BOOL)refreshCards
  pouraHint:(BOOL)refreshTaste
                      pouraCompletion:(void (^)(NSData * _Nullable, NSError * _Nullable))pouraCompletion;

@end

NS_ASSUME_NONNULL_END
