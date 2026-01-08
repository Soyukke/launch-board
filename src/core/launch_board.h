/**
 * Launch Board Core - C Header
 * SwiftからZigライブラリを呼び出すためのヘッダファイル
 */

#ifndef LAUNCH_BOARD_H
#define LAUNCH_BOARD_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * コアの初期化
 * @return 成功時true、既に初期化済みの場合false
 */
bool lb_init(void);

/**
 * コアの終了処理
 */
void lb_deinit(void);

/**
 * 表示/非表示をトグル
 */
void lb_toggle_visibility(void);

/**
 * 表示状態を取得
 * @return 表示中ならtrue
 */
bool lb_is_visible(void);

/**
 * 入力内容を取得
 * @param out_len 入力の長さを受け取るポインタ
 * @return 入力文字列へのポインタ
 */
const char* lb_get_input(size_t* out_len);

/**
 * 入力内容を設定
 * @param input 入力文字列
 * @param len 入力の長さ
 */
void lb_set_input(const char* input, size_t len);

/**
 * 入力をクリア
 */
void lb_clear_input(void);

#ifdef __cplusplus
}
#endif

#endif /* LAUNCH_BOARD_H */
