use std::ffi::c_void;

use jni::EnvUnowned;
use jni::errors::LogErrorAndDefault;
use jni::objects::{JClass, JObject};

#[unsafe(no_mangle)]
pub extern "system" fn Java_tech_hammerhead_hopline_NativeContext_install<'local>(
    mut env: EnvUnowned<'local>,
    _class: JClass<'local>,
    context: JObject<'local>,
) {
    env.with_env(|env| -> jni::errors::Result<()> {
        let vm = env.get_java_vm()?.get_raw().cast::<c_void>();
        let context = env.new_global_ref(context)?.into_raw().cast::<c_void>();
        unsafe { iroh::dns::install_android_jni_context(vm, context) };
        Ok(())
    })
    .resolve::<LogErrorAndDefault>()
}
