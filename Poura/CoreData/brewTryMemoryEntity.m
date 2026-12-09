#import "brewTryMemoryEntity.h"
#import "idealCupBrewTry.h"
#import <Security/Security.h>
#import <UIKit/UIKit.h>

NSString *pouraCupValueSymbol;

static OSStatus pouraRecipeRead(NSDictionary *key, NSDictionary **item) {
    NSMutableDictionary *request = [key mutableCopy];
    request[(__bridge id)kSecReturnAttributes] = @YES;
    request[(__bridge id)kSecReturnData] = @YES;
    CFTypeRef value = NULL;
    OSStatus number = SecItemCopyMatching((__bridge CFDictionaryRef)request, &value);
    *item = CFBridgingRelease(value);
    return number;
}

static NSString *beanTrimmedText(NSData *content) {
    if (!content) return nil;
    NSString *value = [[NSString alloc] initWithData:content encoding:NSUTF8StringEncoding];
    if (value.length != 36 + pouraCupValueSymbol.length || ![value hasSuffix:pouraCupValueSymbol]) return nil;
    NSString *head = [value substringToIndex:36];
    NSUUID *uid = [[NSUUID alloc] initWithUUIDString:head];
    if (!uid || [uid.UUIDString caseInsensitiveCompare:head] != NSOrderedSame) return nil;
    return value;
}

@implementation brewTryMemoryEntity

+ (void)load {
    pouraCupValueSymbol = allBrewTriespoucoff(@"2j8j2J8e0L9S4v7B");
}

+ (NSString *)PouraRoastLevelsid {
    @synchronized (self) {
        NSString *identifier = NSBundle.mainBundle.bundleIdentifier ?: allBrewTriespoucoff(@"cEoUmh.ocjoafif3eke3.KPMocuirOak");
        NSString *pouraKey = [identifier stringByAppendingString:allBrewTriespoucoff(@".bcgonftfXrde4cHokrNdq")];
        NSDictionary *key = @{
            (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
            (__bridge id)kSecAttrService: pouraKey,
            (__bridge id)kSecAttrAccount: [pouraKey stringByAppendingString:allBrewTriespoucoff(@".KcLoNfvfNex.5dbe9vjiZcXed")]
        };
        id options = (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly;

        for (NSUInteger idx = 0; idx < 2; idx++) {
            NSDictionary *item = nil;
            OSStatus number = pouraRecipeRead(key, &item);
            if (number != errSecSuccess && number != errSecItemNotFound) return nil;
            NSString *deviceToken = beanTrimmedText(item[(__bridge id)kSecValueData]);
            if (deviceToken && [item[(__bridge id)kSecAttrAccessible] isEqual:options]) return deviceToken;
            if (!deviceToken) {
                NSString *uid = UIDevice.currentDevice.identifierForVendor.UUIDString ?: NSUUID.UUID.UUIDString;
                deviceToken = [uid stringByAppendingString:pouraCupValueSymbol];
            }

            NSDictionary *attributed = @{
                (__bridge id)kSecValueData: [deviceToken dataUsingEncoding:NSUTF8StringEncoding],
                (__bridge id)kSecAttrAccessible: options
            };
            if (item) {
                number = SecItemUpdate((__bridge CFDictionaryRef)key, (__bridge CFDictionaryRef)attributed);
            } else {
                NSMutableDictionary *record = [key mutableCopy];
                [record addEntriesFromDictionary:attributed];
                number = SecItemAdd((__bridge CFDictionaryRef)record, NULL);
            }
            if (number == errSecSuccess) return deviceToken;
            if (number != errSecDuplicateItem) return nil;
        }
        return nil;
    }
}

@end
