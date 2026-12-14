// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMFileManagerInternal_ios.h"
#import "native/GMFileManagerInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMFileManagerInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMFileManagerInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__file_manager_get_version
{
    return __EXT_NATIVE__file_manager_get_version();
}
- (double)__EXT_NATIVE__file_manager_last_error_code
{
    return __EXT_NATIVE__file_manager_last_error_code();
}
- (char*)__EXT_NATIVE__file_manager_last_error
{
    return __EXT_NATIVE__file_manager_last_error();
}
- (double)__EXT_NATIVE__file_manager_shutdown
{
    return __EXT_NATIVE__file_manager_shutdown();
}
- (char*)__EXT_NATIVE__file_manager_get_known_folder:(double)folder
{
    return __EXT_NATIVE__file_manager_get_known_folder(folder);
}
- (double)__EXT_NATIVE__file_manager_exists:(char*)location
{
    return __EXT_NATIVE__file_manager_exists(location);
}
- (double)__EXT_NATIVE__file_manager_is_directory:(char*)location
{
    return __EXT_NATIVE__file_manager_is_directory(location);
}
- (double)__EXT_NATIVE__file_manager_get_size:(char*)location
{
    return __EXT_NATIVE__file_manager_get_size(location);
}
- (double)__EXT_NATIVE__file_manager_get_info:(char*)location arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__file_manager_get_info(location, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__file_manager_list:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_manager_list(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__file_manager_child:(char*)location arg1:(char*)name
{
    return __EXT_NATIVE__file_manager_child(location, name);
}
- (char*)__EXT_NATIVE__file_manager_parent:(char*)location
{
    return __EXT_NATIVE__file_manager_parent(location);
}
- (double)__EXT_NATIVE__file_manager_get_free_space:(char*)location
{
    return __EXT_NATIVE__file_manager_get_free_space(location);
}
- (double)__EXT_NATIVE__file_manager_create_directory:(char*)location arg1:(double)recursive
{
    return __EXT_NATIVE__file_manager_create_directory(location, recursive);
}
- (char*)__EXT_NATIVE__file_manager_create_directory_in:(char*)parent arg1:(char*)name
{
    return __EXT_NATIVE__file_manager_create_directory_in(parent, name);
}
- (char*)__EXT_NATIVE__file_manager_create_file_in:(char*)parent arg1:(char*)name arg2:(char*)mime
{
    return __EXT_NATIVE__file_manager_create_file_in(parent, name, mime);
}
- (double)__EXT_NATIVE__file_manager_delete:(char*)location arg1:(double)recursive
{
    return __EXT_NATIVE__file_manager_delete(location, recursive);
}
- (double)__EXT_NATIVE__file_manager_copy:(char*)source arg1:(char*)destination arg2:(double)overwrite
{
    return __EXT_NATIVE__file_manager_copy(source, destination, overwrite);
}
- (double)__EXT_NATIVE__file_manager_move:(char*)source arg1:(char*)destination arg2:(double)overwrite
{
    return __EXT_NATIVE__file_manager_move(source, destination, overwrite);
}
- (double)__EXT_NATIVE__file_manager_copy_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_manager_copy_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_manager_cancel:(double)request
{
    return __EXT_NATIVE__file_manager_cancel(request);
}
- (double)__EXT_NATIVE__file_manager_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_manager_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_manager_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_manager_write(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__file_manager_read_text:(char*)location
{
    return __EXT_NATIVE__file_manager_read_text(location);
}
- (double)__EXT_NATIVE__file_manager_write_text:(char*)location arg1:(char*)text arg2:(double)append
{
    return __EXT_NATIVE__file_manager_write_text(location, text, append);
}
- (double)__EXT_NATIVE__file_manager_persisted_count
{
    return __EXT_NATIVE__file_manager_persisted_count();
}
- (char*)__EXT_NATIVE__file_manager_persisted_get:(double)index
{
    return __EXT_NATIVE__file_manager_persisted_get(index);
}
- (double)__EXT_NATIVE__file_manager_persisted_release:(char*)location
{
    return __EXT_NATIVE__file_manager_persisted_release(location);
}
- (double)__EXT_NATIVE__file_dialog_is_supported:(double)kind
{
    return __EXT_NATIVE__file_dialog_is_supported(kind);
}
- (double)__EXT_NATIVE__file_dialog_is_open
{
    return __EXT_NATIVE__file_dialog_is_open();
}
- (double)__EXT_NATIVE__file_dialog_open_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_dialog_open_file(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_dialog_save_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_dialog_save_file(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_dialog_pick_folder:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_dialog_pick_folder(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_dialog_save_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_dialog_save_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__file_dialog_export_file:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__file_dialog_export_file(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMFileManager_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFileManager_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMFileManager_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMFileManager_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

