//
//  ViewState.swift
//  UserPost
//
//  Created by Yogesh Rathore on 29/11/26.
//

/// Genric, reusable screen state. Any future screen can reuse it.
enum ViewState<Value: Equatable>: Equatable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}
