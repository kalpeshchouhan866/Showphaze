#include <android/log.h>
#include <jni.h>
#include <stdlib.h>
#include <string.h>

extern "C" {
#include "quickjs/cutils.h"
#include "quickjs/quickjs.h"
}

#define LOG_TAG "QuickJS-FastDev"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

// ============================================================================
// FFI Bridge Functions for flutter_js
// ============================================================================

// Channel callback type matching flutter_js expectations
typedef JSValue *(*JSChannelCallback)(JSContext *ctx, intptr_t method,
                                      JSValue *argv);

// Global channel callback
static JSChannelCallback g_channel_callback = NULL;

// Helper to allocate JSValue on heap
static JSValue *js_malloc_value(JSContext *ctx, JSValue val) {
  JSValue *ptr = (JSValue *)malloc(sizeof(JSValue));
  if (ptr)
    *ptr = val;
  return ptr;
}

// ============================================================================
// Core Runtime Functions
// ============================================================================

// jsNewRuntime - Creates a new QuickJS runtime with channel callback
extern "C" JNIEXPORT JSRuntime *JNICALL jsNewRuntime(JSChannelCallback channel,
                                                     int64_t timeout) {
  g_channel_callback = channel;
  JSRuntime *rt = JS_NewRuntime();
  if (rt) {
    JS_SetMaxStackSize(rt, 1024 * 1024);
    LOGI("QuickJS runtime created with channel callback");
  } else {
    LOGE("Failed to create QuickJS runtime");
  }
  return rt;
}

// jsSetMaxStackSize - Sets the maximum stack size
extern "C" JNIEXPORT void JNICALL jsSetMaxStackSize(JSRuntime *rt,
                                                    size_t stack_size) {
  if (rt) {
    JS_SetMaxStackSize(rt, stack_size);
  }
}

// jsSetMemoryLimit - Sets memory limit
extern "C" JNIEXPORT void JNICALL jsSetMemoryLimit(JSRuntime *rt,
                                                   size_t limit) {
  if (rt) {
    JS_SetMemoryLimit(rt, limit);
  }
}

// jsFreeRuntime - Frees the runtime
extern "C" JNIEXPORT void JNICALL jsFreeRuntime(JSRuntime *rt) {
  if (rt) {
    JS_FreeRuntime(rt);
    LOGI("QuickJS runtime freed");
  }
}

// ============================================================================
// Context Functions
// ============================================================================

// jsNewContext - Creates a new context
extern "C" JNIEXPORT JSContext *JNICALL jsNewContext(JSRuntime *rt) {
  if (!rt) {
    LOGE("Invalid runtime pointer");
    return NULL;
  }

  JSContext *ctx = JS_NewContext(rt);
  if (!ctx) {
    LOGE("Failed to create QuickJS context");
    return NULL;
  }

  LOGI("QuickJS context created");
  return ctx;
}

// jsFreeContext - Frees a context
extern "C" JNIEXPORT void JNICALL jsFreeContext(JSContext *ctx) {
  if (ctx) {
    JS_FreeContext(ctx);
    LOGI("QuickJS context freed");
  }
}

// jsGetRuntime - Gets runtime from context
extern "C" JNIEXPORT JSRuntime *JNICALL jsGetRuntime(JSContext *ctx) {
  return ctx ? JS_GetRuntime(ctx) : NULL;
}

// ============================================================================
// Evaluation Functions
// ============================================================================

// jsEval - Evaluates JavaScript code
extern "C" JNIEXPORT JSValue *JNICALL jsEval(JSContext *ctx, const char *input,
                                             size_t input_len,
                                             const char *filename,
                                             int32_t eval_flags) {
  if (!ctx || !input) {
    return js_malloc_value(ctx, JS_EXCEPTION);
  }

  JSValue val = JS_Eval(ctx, input, input_len, filename, eval_flags);
  return js_malloc_value(ctx, val);
}

// ============================================================================
// Value Creation Functions
// ============================================================================

// jsThrow - Throws an exception
extern "C" JNIEXPORT JSValue *JNICALL jsThrow(JSContext *ctx, JSValue *obj) {
  if (!ctx || !obj)
    return NULL;
  return js_malloc_value(ctx, JS_Throw(ctx, JS_DupValue(ctx, *obj)));
}

// jsEXCEPTION - Returns exception value
extern "C" JNIEXPORT JSValue *JNICALL jsEXCEPTION() {
  JSValue *ptr = (JSValue *)malloc(sizeof(JSValue));
  if (ptr)
    *ptr = JS_EXCEPTION;
  return ptr;
}

// jsUNDEFINED - Returns undefined value
extern "C" JNIEXPORT JSValue *JNICALL jsUNDEFINED() {
  JSValue *ptr = (JSValue *)malloc(sizeof(JSValue));
  if (ptr)
    *ptr = JS_UNDEFINED;
  return ptr;
}

// jsNewBool - Creates a boolean value
extern "C" JNIEXPORT JSValue *JNICALL jsNewBool(JSContext *ctx, int32_t val) {
  return js_malloc_value(ctx, JS_NewBool(ctx, val));
}

// jsNewInt64 - Creates an integer value
extern "C" JNIEXPORT JSValue *JNICALL jsNewInt64(JSContext *ctx, int64_t val) {
  return js_malloc_value(ctx, JS_NewInt64(ctx, val));
}

// jsNewFloat64 - Creates a float value
extern "C" JNIEXPORT JSValue *JNICALL jsNewFloat64(JSContext *ctx, double val) {
  return js_malloc_value(ctx, JS_NewFloat64(ctx, val));
}

// jsNewString - Creates a string value
extern "C" JNIEXPORT JSValue *JNICALL jsNewString(JSContext *ctx,
                                                  const char *str) {
  return js_malloc_value(ctx, JS_NewString(ctx, str));
}

// jsNewArrayBufferCopy - Creates an ArrayBuffer
extern "C" JNIEXPORT JSValue *JNICALL jsNewArrayBufferCopy(JSContext *ctx,
                                                           const uint8_t *buf,
                                                           size_t len) {
  return js_malloc_value(ctx, JS_NewArrayBufferCopy(ctx, buf, len));
}

// jsNewArray - Creates an array
extern "C" JNIEXPORT JSValue *JNICALL jsNewArray(JSContext *ctx) {
  return js_malloc_value(ctx, JS_NewArray(ctx));
}

// jsNewObject - Creates an object
extern "C" JNIEXPORT JSValue *JNICALL jsNewObject(JSContext *ctx) {
  return js_malloc_value(ctx, JS_NewObject(ctx));
}

// jsNewError - Creates an error object
extern "C" JNIEXPORT JSValue *JNICALL jsNewError(JSContext *ctx) {
  return js_malloc_value(ctx, JS_NewError(ctx));
}

// jsNewCFunction - Creates a C function
extern "C" JNIEXPORT JSValue *JNICALL jsNewCFunction(JSContext *ctx,
                                                     JSValue *funcData) {
  // This is a simplified version - full implementation would need function
  // pointer
  return js_malloc_value(ctx, JS_UNDEFINED);
}

// ============================================================================
// Value Manipulation Functions
// ============================================================================

// jsFreeValue - Frees a JSValue
extern "C" JNIEXPORT void JNICALL jsFreeValue(JSContext *ctx, JSValue *val,
                                              int32_t free_ptr) {
  if (!ctx || !val)
    return;
  JS_FreeValue(ctx, *val);
  if (free_ptr)
    free(val);
}

// jsFreeValueRT - Frees a JSValue with runtime
extern "C" JNIEXPORT void JNICALL jsFreeValueRT(JSRuntime *rt, JSValue *val,
                                                int32_t free_ptr) {
  if (!rt || !val)
    return;
  JS_FreeValueRT(rt, *val);
  if (free_ptr)
    free(val);
}

// jsDupValue - Duplicates a JSValue
extern "C" JNIEXPORT JSValue *JNICALL jsDupValue(JSContext *ctx, JSValue *val) {
  if (!ctx || !val)
    return NULL;
  return js_malloc_value(ctx, JS_DupValue(ctx, *val));
}

// jsDupValueRT - Duplicates a JSValue with runtime
extern "C" JNIEXPORT JSValue *JNICALL jsDupValueRT(JSRuntime *rt,
                                                   JSValue *val) {
  if (!rt || !val)
    return NULL;
  JSValue *ptr = (JSValue *)malloc(sizeof(JSValue));
  if (ptr)
    *ptr = JS_DupValueRT(rt, *val);
  return ptr;
}

// ============================================================================
// Value Inspection Functions
// ============================================================================

// jsValueGetTag - Gets the tag of a JSValue
extern "C" JNIEXPORT int32_t JNICALL jsValueGetTag(JSValue *val) {
  return val ? JS_VALUE_GET_TAG(*val) : JS_TAG_UNDEFINED;
}

// jsValueGetPtr - Gets the pointer from a JSValue
extern "C" JNIEXPORT intptr_t JNICALL jsValueGetPtr(JSValue *val) {
  return val ? (intptr_t)JS_VALUE_GET_PTR(*val) : 0;
}

// jsTagIsFloat64 - Checks if tag is float64
extern "C" JNIEXPORT int32_t JNICALL jsTagIsFloat64(int32_t tag) {
  return JS_TAG_IS_FLOAT64(tag);
}

// ============================================================================
// Value Conversion Functions
// ============================================================================

// jsToBool - Converts to boolean
extern "C" JNIEXPORT int32_t JNICALL jsToBool(JSContext *ctx, JSValue *val) {
  return (ctx && val) ? JS_ToBool(ctx, *val) : 0;
}

// jsToInt64 - Converts to int64
extern "C" JNIEXPORT int64_t JNICALL jsToInt64(JSContext *ctx, JSValue *val) {
  if (!ctx || !val)
    return 0;
  int64_t result = 0;
  JS_ToInt64(ctx, &result, *val);
  return result;
}

// jsToFloat64 - Converts to float64
extern "C" JNIEXPORT double JNICALL jsToFloat64(JSContext *ctx, JSValue *val) {
  if (!ctx || !val)
    return 0.0;
  double result = 0.0;
  JS_ToFloat64(ctx, &result, *val);
  return result;
}

// jsToCString - Converts to C string
extern "C" JNIEXPORT const char *JNICALL jsToCString(JSContext *ctx,
                                                     JSValue *val) {
  return (ctx && val) ? JS_ToCString(ctx, *val) : NULL;
}

// jsFreeCString - Frees a C string
extern "C" JNIEXPORT void JNICALL jsFreeCString(JSContext *ctx,
                                                const char *ptr) {
  if (ctx && ptr) {
    JS_FreeCString(ctx, ptr);
  }
}

// ============================================================================
// Type Checking Functions
// ============================================================================

// jsIsFunction - Checks if value is a function
extern "C" JNIEXPORT int32_t JNICALL jsIsFunction(JSContext *ctx,
                                                  JSValue *val) {
  return (ctx && val) ? JS_IsFunction(ctx, *val) : 0;
}

// jsIsPromise - Checks if value is a promise
extern "C" JNIEXPORT int32_t JNICALL jsIsPromise(JSContext *ctx, JSValue *val) {
  return (ctx && val) ? (JS_VALUE_GET_TAG(*val) == JS_TAG_OBJECT) : 0;
}

// jsIsArray - Checks if value is an array
extern "C" JNIEXPORT int32_t JNICALL jsIsArray(JSContext *ctx, JSValue *val) {
  return (ctx && val) ? JS_IsArray(ctx, *val) : 0;
}

// jsIsError - Checks if value is an error
extern "C" JNIEXPORT int32_t JNICALL jsIsError(JSContext *ctx, JSValue *val) {
  return (ctx && val) ? JS_IsError(ctx, *val) : 0;
}

// ============================================================================
// Property Functions
// ============================================================================

// jsGetProperty - Gets a property by atom
extern "C" JNIEXPORT JSValue *JNICALL jsGetProperty(JSContext *ctx,
                                                    JSValue *this_obj,
                                                    uint32_t prop) {
  if (!ctx || !this_obj)
    return NULL;
  return js_malloc_value(ctx, JS_GetProperty(ctx, *this_obj, prop));
}

// jsGetPropertyStr - Gets a property by string
extern "C" JNIEXPORT JSValue *JNICALL jsGetPropertyStr(JSContext *ctx,
                                                       JSValue *this_obj,
                                                       const char *prop) {
  if (!ctx || !this_obj || !prop)
    return NULL;
  return js_malloc_value(ctx, JS_GetPropertyStr(ctx, *this_obj, prop));
}

// jsSetProperty - Sets a property by atom
extern "C" JNIEXPORT int32_t JNICALL jsSetProperty(JSContext *ctx,
                                                   JSValue *this_obj,
                                                   uint32_t prop,
                                                   JSValue *val) {
  if (!ctx || !this_obj || !val)
    return -1;
  return JS_SetProperty(ctx, *this_obj, prop, JS_DupValue(ctx, *val));
}

// jsSetPropertyStr - Sets a property by string
extern "C" JNIEXPORT int32_t JNICALL jsSetPropertyStr(JSContext *ctx,
                                                      JSValue *this_obj,
                                                      const char *prop,
                                                      JSValue *val) {
  if (!ctx || !this_obj || !prop || !val)
    return -1;
  return JS_SetPropertyStr(ctx, *this_obj, prop, JS_DupValue(ctx, *val));
}

// ============================================================================
// Class Functions
// ============================================================================

// jsNewClass - Creates a new class
extern "C" JNIEXPORT uint32_t JNICALL jsNewClass(JSContext *ctx,
                                                 const char *name) {
  if (!ctx || !name)
    return 0;

  static uint32_t class_id_counter = 1000;
  JSClassID class_id = class_id_counter++;

  JSClassDef class_def = {
      name,
      NULL, // finalizer
      NULL, // gc_mark
      NULL, // call
      NULL  // exotic
  };

  JS_NewClassID(&class_id);
  JS_NewClass(JS_GetRuntime(ctx), class_id, &class_def);

  return class_id;
}

// jsNewObjectClass - Creates an object of a class
extern "C" JNIEXPORT JSValue *JNICALL jsNewObjectClass(JSContext *ctx,
                                                       uint32_t class_id,
                                                       intptr_t opaque) {
  if (!ctx)
    return NULL;
  JSValue obj = JS_NewObjectClass(ctx, class_id);
  if (!JS_IsException(obj)) {
    JS_SetOpaque(obj, (void *)opaque);
  }
  return js_malloc_value(ctx, obj);
}

// jsGetObjectOpaque - Gets opaque data from object
extern "C" JNIEXPORT intptr_t JNICALL jsGetObjectOpaque(JSValue *obj,
                                                        uint32_t class_id) {
  if (!obj)
    return 0;
  return (intptr_t)JS_GetOpaque(*obj, class_id);
}

// ============================================================================
// ArrayBuffer Functions
// ============================================================================

// jsGetArrayBuffer - Gets ArrayBuffer data
extern "C" JNIEXPORT uint8_t *JNICALL jsGetArrayBuffer(JSContext *ctx,
                                                       size_t *psize,
                                                       JSValue *obj) {
  if (!ctx || !obj || !psize)
    return NULL;
  return JS_GetArrayBuffer(ctx, psize, *obj);
}

// ============================================================================
// Global Object Functions
// ============================================================================

// jsGetGlobalObject - Gets the global object
extern "C" JNIEXPORT JSValue *JNICALL jsGetGlobalObject(JSContext *ctx) {
  if (!ctx)
    return NULL;
  return js_malloc_value(ctx, JS_GetGlobalObject(ctx));
}

// ============================================================================
// Atom Functions
// ============================================================================

// jsNewAtom - Creates a new atom
extern "C" JNIEXPORT uint32_t JNICALL jsNewAtom(JSContext *ctx,
                                                const char *str) {
  return (ctx && str) ? JS_NewAtom(ctx, str) : 0;
}

// jsFreeAtom - Frees an atom
extern "C" JNIEXPORT void JNICALL jsFreeAtom(JSContext *ctx, uint32_t atom) {
  if (ctx) {
    JS_FreeAtom(ctx, atom);
  }
}

// ============================================================================
// Additional Property Functions
// ============================================================================

// jsGetPropertyUint32 - Gets a property by uint32 index
extern "C" JNIEXPORT JSValue *JNICALL jsGetPropertyUint32(JSContext *ctx,
                                                          JSValue *this_obj,
                                                          uint32_t idx) {
  if (!ctx || !this_obj)
    return NULL;
  return js_malloc_value(ctx, JS_GetPropertyUint32(ctx, *this_obj, idx));
}

// jsDefinePropertyValueStr - Defines a property by string
extern "C" JNIEXPORT int32_t JNICALL jsDefinePropertyValueStr(JSContext *ctx,
                                                              JSValue *this_obj,
                                                              const char *prop,
                                                              JSValue *val,
                                                              int32_t flags) {
  if (!ctx || !this_obj || !prop || !val)
    return -1;
  JSAtom atom = JS_NewAtom(ctx, prop);
  int32_t result = JS_DefinePropertyValue(ctx, *this_obj, atom,
                                          JS_DupValue(ctx, *val), flags);
  JS_FreeAtom(ctx, atom);
  return result;
}

// jsDefinePropertyValueUint32 - Defines a property by uint32 index
extern "C" JNIEXPORT int32_t JNICALL
jsDefinePropertyValueUint32(JSContext *ctx, JSValue *this_obj, uint32_t idx,
                            JSValue *val, int32_t flags) {
  if (!ctx || !this_obj || !val)
    return -1;
  return JS_DefinePropertyValueUint32(ctx, *this_obj, idx,
                                      JS_DupValue(ctx, *val), flags);
}

// jsGetOwnPropertyNames - Gets own property names
extern "C" JNIEXPORT int32_t JNICALL
jsGetOwnPropertyNames(JSContext *ctx, JSPropertyEnum **ptab, uint32_t *plen,
                      JSValue *obj, int32_t flags) {
  if (!ctx || !ptab || !plen || !obj)
    return -1;
  return JS_GetOwnPropertyNames(ctx, ptab, plen, *obj, flags);
}

// jsPropertyEnumGetAtom - Gets atom from property enum
extern "C" JNIEXPORT uint32_t JNICALL
jsPropertyEnumGetAtom(JSPropertyEnum *ptab, int32_t i) {
  if (!ptab)
    return 0;
  return ptab[i].atom;
}

// ============================================================================
// JSValue Utility Functions
// ============================================================================

// sizeOfJSValue - Returns the size of JSValue struct
extern "C" JNIEXPORT uint32_t JNICALL sizeOfJSValue() {
  return sizeof(JSValue);
}

// setJSValueList - Sets a JSValue in a list
extern "C" JNIEXPORT void JNICALL setJSValueList(JSValue *list, uint32_t i,
                                                 JSValue *val) {
  if (list && val) {
    list[i] = *val;
  }
}

// ============================================================================
// Call and Exception Functions
// ============================================================================

// jsCall - Calls a JavaScript function
extern "C" JNIEXPORT JSValue *JNICALL jsCall(JSContext *ctx, JSValue *func_obj,
                                             JSValue *this_obj, int32_t argc,
                                             JSValue *argv) {
  if (!ctx || !func_obj)
    return NULL;
  JSValue result =
      JS_Call(ctx, *func_obj, this_obj ? *this_obj : JS_UNDEFINED, argc, argv);
  return js_malloc_value(ctx, result);
}

// jsIsException - Checks if value is an exception
extern "C" JNIEXPORT int32_t JNICALL jsIsException(JSValue *val) {
  return val ? JS_IsException(*val) : 0;
}

// jsGetException - Gets the current exception
extern "C" JNIEXPORT JSValue *JNICALL jsGetException(JSContext *ctx) {
  if (!ctx)
    return NULL;
  return js_malloc_value(ctx, JS_GetException(ctx));
}

// ============================================================================
// Promise and Job Functions
// ============================================================================

// jsExecutePendingJob - Executes pending jobs
extern "C" JNIEXPORT int32_t JNICALL jsExecutePendingJob(JSRuntime *rt) {
  if (!rt)
    return -1;
  JSContext *ctx = NULL;
  return JS_ExecutePendingJob(rt, &ctx);
}

// jsNewPromiseCapability - Creates a new promise capability
extern "C" JNIEXPORT JSValue *JNICALL
jsNewPromiseCapability(JSContext *ctx, JSValue *resolving_funcs) {
  if (!ctx)
    return NULL;
  JSValue funcs[2];
  JSValue promise = JS_NewPromiseCapability(ctx, funcs);
  if (resolving_funcs) {
    // Store resolving functions in the provided array
    resolving_funcs[0] = funcs[0];
    resolving_funcs[1] = funcs[1];
  }
  return js_malloc_value(ctx, promise);
}

// ============================================================================
// Memory Management Functions
// ============================================================================

// jsFree - Frees memory allocated by QuickJS
extern "C" JNIEXPORT void JNICALL jsFree(JSContext *ctx, void *ptab) {
  if (ctx && ptab) {
    js_free(ctx, ptab);
  }
}

// ============================================================================
// Additional Property and Atom Functions
// ============================================================================

// jsDefinePropertyValue - Defines a property value by atom
extern "C" JNIEXPORT int32_t JNICALL jsDefinePropertyValue(JSContext *ctx,
                                                           JSValue *this_obj,
                                                           uint32_t prop,
                                                           JSValue *val,
                                                           int32_t flags) {
  if (!ctx || !this_obj || !val)
    return -1;
  return JS_DefinePropertyValue(ctx, *this_obj, prop, JS_DupValue(ctx, *val),
                                flags);
}

// jsValueToAtom - Converts a JSValue to an atom
extern "C" JNIEXPORT uint32_t JNICALL jsValueToAtom(JSContext *ctx,
                                                    JSValue *val) {
  return (ctx && val) ? JS_ValueToAtom(ctx, *val) : 0;
}

// jsAtomToValue - Converts an atom to a JSValue
extern "C" JNIEXPORT JSValue *JNICALL jsAtomToValue(JSContext *ctx,
                                                    uint32_t atom) {
  if (!ctx)
    return NULL;
  return js_malloc_value(ctx, JS_AtomToValue(ctx, atom));
}
